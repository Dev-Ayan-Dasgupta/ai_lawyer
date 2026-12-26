import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/record_widgets.dart';
import '../../../data/api_client.dart';
import '../../clients/presentation/client_dialog.dart';

class MattersPage extends ConsumerStatefulWidget {
  const MattersPage({super.key});

  @override
  ConsumerState<MattersPage> createState() => _MattersPageState();
}

enum _MatterViewMode { list, cards, details }

class _MattersPageState extends ConsumerState<MattersPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = 'All';
  _MatterViewMode _viewMode = _MatterViewMode.list;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final matters = ref.watch(mattersProvider);
    final clients = ref.watch(clientsProvider);
    final records = matters.valueOrNull ?? <MatterRecord>[];
    final clientRecords = clients.valueOrNull ?? <ClientRecord>[];
    final clientNames = {
      for (final client in clientRecords) client.id: client.name,
    };
    final query = _query.trim().toLowerCase();
    final filtered = records.where((matter) {
      final isClosed = const {
        'closed',
        'resolved',
        'archived',
      }.contains(matter.status.toLowerCase());
      if (_statusFilter == 'Active' && isClosed) return false;
      if (_statusFilter == 'Closed' && !isClosed) return false;
      if (query.isEmpty) return true;
      return [
        matter.title,
        matter.caseNumber ?? '',
        matter.court ?? '',
        matter.matterType ?? '',
        clientNames[matter.clientId] ?? '',
      ].any((value) => value.toLowerCase().contains(query));
    }).toList();
    return PageFrame(
      title: 'Matters',
      subtitle:
          '${records.length} total · ${records.where((m) => !const {"closed", "resolved", "archived"}.contains(m.status.toLowerCase())).length} active',
      action: FilledButton.icon(
        onPressed: clients.isLoading
            ? null
            : clients.hasError
            ? () => ref.invalidate(clientsProvider)
            : clients.valueOrNull?.isEmpty == true
            ? () => showClientDialog(context, ref)
            : () => showMatterDialog(context, ref, clients.value!),
        icon: const Icon(Icons.add, size: 17),
        label: Text(
          clients.valueOrNull?.isEmpty == true
              ? 'Add a client first'
              : 'New matter',
        ),
        style: FilledButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search by matter, client, court or case number',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close, size: 18),
                    ),
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final filter in const ['All', 'Active', 'Closed'])
                ChoiceChip(
                  label: Text(filter),
                  selected: _statusFilter == filter,
                  onSelected: (_) => setState(() => _statusFilter = filter),
                ),
              const SizedBox(width: 8),
              SegmentedButton<_MatterViewMode>(
                segments: const [
                  ButtonSegment(
                    value: _MatterViewMode.list,
                    label: Text('List'),
                    icon: Icon(Icons.view_list_outlined),
                  ),
                  ButtonSegment(
                    value: _MatterViewMode.cards,
                    label: Text('Cards'),
                    icon: Icon(Icons.grid_view_outlined),
                  ),
                  ButtonSegment(
                    value: _MatterViewMode.details,
                    label: Text('Details'),
                    icon: Icon(Icons.subject_rounded),
                  ),
                ],
                selected: {_viewMode},
                onSelectionChanged: (selection) =>
                    setState(() => _viewMode = selection.first),
                showSelectedIcon: false,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (matters.isLoading)
            const LoadingRecords()
          else if (matters.hasError)
            RecordError(message: apiErrorMessage(matters.error!))
          else if (records.isEmpty)
            const EmptyRecords(
              icon: Icons.folder_open_outlined,
              title: 'No matters yet',
              detail: 'Create a matter and link it to one of your clients.',
            )
          else if (filtered.isEmpty)
            const EmptyRecords(
              icon: Icons.search_off_rounded,
              title: 'No matching matters',
              detail: 'Try a different search or status filter.',
            )
          else if (_viewMode == _MatterViewMode.details)
            Column(
              children: filtered.map((matter) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DetailedMatterCard(
                    matter: matter,
                    clientName: clientNames[matter.clientId] ?? 'Client',
                    onTap: () => context.go('/matters/${matter.id}'),
                  ),
                );
              }).toList(),
            )
          else if (_viewMode == _MatterViewMode.cards)
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth < 650
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 16) / 2;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: filtered.map((matter) {
                    final clientName = clientNames[matter.clientId] ?? 'Client';
                    return SizedBox(
                      width: width,
                      child: _MatterCard(
                        matter: matter,
                        clientName: clientName,
                        onTap: () => context.go('/matters/${matter.id}'),
                      ),
                    );
                  }).toList(),
                );
              },
            )
          else
            _MatterBrowserTable(records: filtered, clientNames: clientNames),
        ],
      ),
    );
  }
}

class _MatterBrowserTable extends StatelessWidget {
  const _MatterBrowserTable({required this.records, required this.clientNames});
  final List<MatterRecord> records;
  final Map<String, String> clientNames;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE7EBE6)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        if (MediaQuery.sizeOf(context).width > 650)
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 13, 18, 11),
            child: Row(
              children: [
                Expanded(flex: 5, child: _TableLabel('MATTER')),
                Expanded(flex: 3, child: _TableLabel('CLIENT')),
                Expanded(flex: 4, child: _TableLabel('COURT / CASE')),
                SizedBox(width: 95, child: _TableLabel('STATUS')),
              ],
            ),
          ),
        if (MediaQuery.sizeOf(context).width > 650)
          const Divider(height: 1, color: Color(0xFFEAEEEA)),
        for (var index = 0; index < records.length; index++) ...[
          if (index > 0) const Divider(height: 1, color: Color(0xFFEAEEEA)),
          _MatterBrowserRow(
            matter: records[index],
            clientName: clientNames[records[index].clientId] ?? 'Client',
          ),
        ],
      ],
    ),
  );
}

class _TableLabel extends StatelessWidget {
  const _TableLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: Color(0xFF89948C),
      fontSize: 10,
      letterSpacing: .9,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _MatterBrowserRow extends StatelessWidget {
  const _MatterBrowserRow({required this.matter, required this.clientName});
  final MatterRecord matter;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    final courtCase = [
      if (matter.court?.isNotEmpty == true) matter.court,
      if (matter.caseNumber?.isNotEmpty == true) matter.caseNumber,
    ].join(' · ');
    final wide = MediaQuery.sizeOf(context).width > 650;
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => context.go('/matters/${matter.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: wide
              ? Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5EEE7),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.gavel_rounded,
                              size: 17,
                              color: Color(0xFF9A6136),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  matter.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  matter.matterType ?? 'Matter',
                                  style: const TextStyle(
                                    color: Color(0xFF87938B),
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        clientName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF53625A),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        courtCase.isEmpty ? 'Not set' : courtCase,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF647169),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 95,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: StatusPill(status: matter.status),
                      ),
                    ),
                  ],
                )
              : _MatterCompactRow(
                  initials: initialsFor(clientName),
                  name: matter.title,
                  type: [
                    clientName,
                    courtCase,
                  ].where((text) => text.isNotEmpty).join(' · '),
                  status: matter.status,
                ),
        ),
      ),
    );
  }
}

class _MatterCompactRow extends StatelessWidget {
  const _MatterCompactRow({
    required this.initials,
    required this.name,
    required this.type,
    required this.status,
  });
  final String initials;
  final String name;
  final String type;
  final String status;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
    child: Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: const Color(0xFFF5EEE7),
          child: Text(
            initials,
            style: const TextStyle(
              color: ink,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                type,
                style: const TextStyle(color: Color(0xFF87938B), fontSize: 10),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        StatusPill(status: status),
      ],
    ),
  );
}

class _MatterCard extends StatelessWidget {
  const _MatterCard({
    required this.matter,
    required this.clientName,
    required this.onTap,
  });
  final MatterRecord matter;
  final String clientName;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE7EBE6)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.gavel_rounded,
                  size: 18,
                  color: Color(0xFF9A6136),
                ),
                const Spacer(),
                StatusPill(status: matter.status),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              matter.title,
              style: const TextStyle(
                color: ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              clientName,
              style: const TextStyle(color: Color(0xFF647169), fontSize: 12),
            ),
            const SizedBox(height: 5),
            Text(
              [matter.court, matter.caseNumber]
                  .whereType<String>()
                  .where((value) => value.isNotEmpty)
                  .join(' · '),
              style: const TextStyle(color: Color(0xFF87938B), fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DetailedMatterCard extends StatelessWidget {
  const _DetailedMatterCard({
    required this.matter,
    required this.clientName,
    required this.onTap,
  });
  final MatterRecord matter;
  final String clientName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final caseDetails = [
      if (matter.matterType?.isNotEmpty == true) matter.matterType,
      if (matter.caseNumber?.isNotEmpty == true) matter.caseNumber,
    ].join(' · ');
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE7EBE6)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 17, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            matter.title,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        StatusPill(status: matter.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      caseDetails.isEmpty ? 'Matter' : caseDetails,
                      style: const TextStyle(
                        color: Color(0xFF7B887F),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 30,
                      runSpacing: 14,
                      children: [
                        _MatterFact(
                          icon: Icons.person_outline_rounded,
                          label: 'Client',
                          value: clientName,
                        ),
                        _MatterFact(
                          icon: Icons.account_balance_outlined,
                          label: 'Court',
                          value: matter.court?.isNotEmpty == true
                              ? matter.court!
                              : 'Not set',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MatterDateFact(
                            label: 'Next hearing',
                            value: 'Not scheduled',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MatterDateFact(
                            label: 'Deadlines',
                            value: 'Not tracked yet',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEAEEEA)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Text(
                      clientName,
                      style: const TextStyle(
                        color: Color(0xFF68766E),
                        fontSize: 11,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Open matter',
                      style: TextStyle(
                        color: forest,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward, color: forest, size: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatterFact extends StatelessWidget {
  const _MatterFact({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF718077), size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Color(0xFF87938B), fontSize: 10),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MatterDateFact extends StatelessWidget {
  const _MatterDateFact({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9F7),
      border: Border.all(color: const Color(0xFFE9EDE9)),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFF87938B),
            fontSize: 9,
            letterSpacing: .7,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF53625A),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Future<void> showMatterDialog(
  BuildContext context,
  WidgetRef ref,
  List<ClientRecord> clients,
) async {
  if (clients.isEmpty) return;
  final title = TextEditingController();
  final court = TextEditingController();
  final caseNumber = TextEditingController();
  var selectedClientId = clients.first.id;
  String? matterType;
  String? error;
  var busy = false;
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Create a matter'),
        content: SizedBox(
          width: 410,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Matter title *',
                  ),
                ),
                const SizedBox(height: 11),
                DropdownButtonFormField<String>(
                  initialValue: selectedClientId,
                  decoration: const InputDecoration(labelText: 'Client *'),
                  items: clients
                      .map(
                        (client) => DropdownMenuItem(
                          value: client.id,
                          child: Text(
                            client.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedClientId = value);
                    }
                  },
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: court,
                  decoration: const InputDecoration(
                    labelText: 'Court (optional)',
                  ),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: caseNumber,
                  decoration: const InputDecoration(
                    labelText: 'Case number (optional)',
                  ),
                ),
                const SizedBox(height: 11),
                DropdownButtonFormField<String>(
                  initialValue: matterType,
                  decoration: const InputDecoration(
                    labelText: 'Matter type (optional)',
                  ),
                  items:
                      const [
                            'Civil',
                            'Criminal',
                            'Commercial',
                            'Family',
                            'Other',
                          ]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                  onChanged: (value) =>
                      setDialogState(() => matterType = value),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      error!,
                      style: const TextStyle(
                        color: Color(0xFFB4473D),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    if (title.text.trim().length < 3) {
                      setDialogState(() => error = 'Enter a matter title.');
                      return;
                    }
                    setDialogState(() {
                      busy = true;
                      error = null;
                    });
                    try {
                      await ref
                          .read(apiClientProvider)
                          .createMatter(
                            clientId: selectedClientId,
                            title: title.text,
                            court: court.text,
                            caseNumber: caseNumber.text,
                            matterType: matterType,
                          );
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, true);
                      }
                    } catch (exception) {
                      setDialogState(() {
                        busy = false;
                        error = apiErrorMessage(exception);
                      });
                    }
                  },
            child: busy
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save matter'),
          ),
        ],
      ),
    ),
  );
  title.dispose();
  court.dispose();
  caseNumber.dispose();
  if (saved == true && context.mounted) {
    ref.invalidate(mattersProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Matter created.')));
  }
}
