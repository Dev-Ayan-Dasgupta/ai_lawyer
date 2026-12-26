import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/api_client.dart';

class MatterStoryTab extends ConsumerStatefulWidget {
  const MatterStoryTab({super.key, required this.matter});
  final MatterDetail matter;

  @override
  ConsumerState<MatterStoryTab> createState() => _MatterStoryTabState();
}

class _MatterStoryTabState extends ConsumerState<MatterStoryTab> {
  static const filters = ['All', 'Orders', 'Hearings', 'Notes', 'Docs'];
  String selectedFilter = 'All';
  final noteController = TextEditingController();
  final noteFocusNode = FocusNode();
  bool billable = false;
  bool saving = false;

  @override
  void dispose() {
    noteController.dispose();
    noteFocusNode.dispose();
    super.dispose();
  }

  Future<void> saveNote() async {
    final body = noteController.text.trim();
    if (body.isEmpty || saving) return;
    setState(() => saving = true);
    try {
      await ref
          .read(apiClientProvider)
          .createMatterStory(
            matterId: widget.matter.id,
            kind: 'note',
            title: body.split('\n').first,
            body: body,
            billable: billable,
          );
      noteController.clear();
      setState(() => billable = false);
      ref.invalidate(matterStoryProvider(widget.matter.id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note saved to this matter.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> addHearing() async {
    final titleController = TextEditingController(text: 'Hearing');
    final bodyController = TextEditingController();
    DateTime date = DateTime(2027, 1, 27);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add a hearing'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Details (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setDialogState(() => date = picked);
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(_dateLabel(date)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save hearing'),
            ),
          ],
        ),
      ),
    );
    if (result != true) {
      titleController.dispose();
      bodyController.dispose();
      return;
    }
    try {
      await ref
          .read(apiClientProvider)
          .createMatterStory(
            matterId: widget.matter.id,
            kind: 'hearing',
            title: titleController.text.trim().isEmpty
                ? 'Hearing'
                : titleController.text.trim(),
            body: bodyController.text.trim().isEmpty
                ? null
                : bodyController.text,
            eventAt: date,
          );
      ref.invalidate(matterStoryProvider(widget.matter.id));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
      }
    } finally {
      titleController.dispose();
      bodyController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = ref.watch(matterStoryProvider(widget.matter.id));
    return story.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(36),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          apiErrorMessage(error),
          style: const TextStyle(color: muted),
        ),
      ),
      data: (records) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 980;
          final items = <Object>[...records, ..._demoItems(widget.matter)]
            ..sort((a, b) => _date(b).compareTo(_date(a)));
          final main = _buildMain(items, true);
          final side = _StorySidebar(matter: widget.matter);
          if (!wide) {
            return Column(children: [main, const SizedBox(height: 24), side]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: main),
              const SizedBox(width: 26),
              Expanded(flex: 3, child: side),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMain(List<Object> items, bool demo) {
    final visible = items
        .where((item) => _matches(item, selectedFilter))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in filters)
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: _FilterPill(
                          label: filter,
                          active: selectedFilter == filter,
                          onTap: () => setState(() => selectedFilter = filter),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => noteFocusNode.requestFocus(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Note'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: addHearing,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Hearing'),
              style: OutlinedButton.styleFrom(
                foregroundColor: orange,
                side: const BorderSide(color: Color(0xFFFFD9C5)),
                backgroundColor: const Color(0xFFFFF5EF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _NoteComposer(
          controller: noteController,
          focusNode: noteFocusNode,
          billable: billable,
          saving: saving,
          onTextChanged: () => setState(() {}),
          onBillableChanged: (value) => setState(() => billable = value),
          onSave: saveNote,
        ),
        const SizedBox(height: 18),
        if (demo)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8F2),
              border: Border.all(color: const Color(0xFFFFD7C2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: orange),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'DEMO DATA · These sample entries are not saved to the matter.',
                    style: TextStyle(
                      color: Color(0xFF985326),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        _UpcomingPanel(items: items),
        const SizedBox(height: 14),
        if (visible.isEmpty)
          _StoryEmpty(filter: selectedFilter)
        else
          for (final item in visible) ...[
            _TimelineCard(item: item),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 6),
        const Text(
          'The story starts at the newest. Court orders and hearing records appear alongside notes added by your team.',
          style: TextStyle(color: muted, fontSize: 13),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: active ? ink : const Color(0xFFF3F4F5),
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : muted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _NoteComposer extends StatelessWidget {
  const _NoteComposer({
    required this.controller,
    required this.focusNode,
    required this.billable,
    required this.saving,
    required this.onTextChanged,
    required this.onBillableChanged,
    required this.onSave,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool billable;
  final bool saving;
  final VoidCallback onTextChanged;
  final ValueChanged<bool> onBillableChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFF3D8C8)),
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 14, 8),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: (_) => onTextChanged(),
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Add a case note, phone log, or strategy idea…',
              border: InputBorder.none,
              suffixIcon: Icon(Icons.mic_none, color: muted),
            ),
          ),
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            children: [
              Checkbox(
                value: billable,
                onChanged: (value) => onBillableChanged(value ?? false),
              ),
              const Text(
                'Billable',
                style: TextStyle(color: muted, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              FilledButton(
                onPressed: controller.text.trim().isEmpty || saving
                    ? null
                    : onSave,
                style: FilledButton.styleFrom(backgroundColor: ink),
                child: Text(saving ? 'Saving…' : 'Save note'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _UpcomingPanel extends StatelessWidget {
  const _UpcomingPanel({required this.items});
  final List<Object> items;

  @override
  Widget build(BuildContext context) {
    final hearings = items.where((entry) => _kind(entry) == 'hearing').toList()
      ..sort((a, b) => _date(a).compareTo(_date(b)));
    final next = hearings
        .where((entry) => !_date(entry).isBefore(DateTime.now()))
        .firstOrNull;
    if (next == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F4),
        border: Border.all(color: const Color(0xFFFFCBAE)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UPCOMING',
            style: TextStyle(
              color: orange,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${_kind(next) == 'hearing' ? 'Listed' : _title(next)} ${_dateLabel(_date(next))}',
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.item});
  final Object item;

  @override
  Widget build(BuildContext context) {
    final date = _date(item);
    final body = _body(item);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF1F2F3)),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F3),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                Text(
                  '${date.day}',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _month(date),
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(item),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: muted,
                      height: 1.35,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (_isBillable(item)) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'BILLABLE',
                    style: TextStyle(
                      color: orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _kindLabel(_kind(item)),
            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _StorySidebar extends StatelessWidget {
  const _StorySidebar({required this.matter});
  final MatterDetail matter;

  @override
  Widget build(BuildContext context) {
    final opponent = _opponent(matter.title, matter.client.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SideHeading('KEY FACTS'),
        const SizedBox(height: 10),
        _SideCard(
          child: Column(
            children: [
              _FactRow(label: 'Client', value: matter.client.name),
              _FactRow(
                label: 'Forum',
                value: matter.court ?? 'Not provided',
                detail: matter.court == null ? null : 'Court',
              ),
              const _FactRow(
                label: 'Provision',
                value: 'Bharatiya Nagarik Suraksha Sanhita',
                detail: '§ 438',
              ),
              _FactRow(label: 'Opposing', value: opponent),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _SideHeading('PEOPLE'),
        const SizedBox(height: 10),
        _SideCard(
          child: Column(
            children: [
              _PersonRow(
                name: matter.client.name,
                role: 'Client',
                initials: initialsFor(matter.client.name),
                highlighted: true,
              ),
              const Divider(height: 20),
              _PersonRow(
                name: opponent,
                role: 'Opposing party',
                initials: initialsFor(opponent),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SideHeading extends StatelessWidget {
  const _SideHeading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF999999),
      fontSize: 11,
      letterSpacing: .8,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _SideCard extends StatelessWidget {
  const _SideCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE5E7EA)),
      borderRadius: BorderRadius.circular(15),
    ),
    child: child,
  );
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value, this.detail});
  final String label;
  final String value;
  final String? detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (detail != null)
                Text(
                  detail!,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.role,
    required this.initials,
    this.highlighted = false,
  });
  final String name;
  final String role;
  final String initials;
  final bool highlighted;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 17,
        backgroundColor: highlighted
            ? const Color(0xFFFFF0E8)
            : const Color(0xFFF0F1F2),
        foregroundColor: highlighted ? orange : muted,
        child: Text(
          initials,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(role, style: const TextStyle(color: muted, fontSize: 11)),
          ],
        ),
      ),
    ],
  );
}

class _StoryEmpty extends StatelessWidget {
  const _StoryEmpty({required this.filter});
  final String filter;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 46),
    child: Center(
      child: Column(
        children: [
          const Icon(Icons.forum_outlined, size: 30, color: Color(0xFFB9B9B9)),
          const SizedBox(height: 10),
          Text(
            'No ${filter.toLowerCase()} in this matter yet.',
            style: const TextStyle(color: muted),
          ),
        ],
      ),
    ),
  );
}

List<MatterStoryRecord> _demoItems(MatterDetail matter) {
  final now = DateTime.now();
  final other = _opponent(matter.title, matter.client.name);
  return [
    MatterStoryRecord(
      id: 'demo-hearing',
      matterId: matter.id,
      kind: 'hearing',
      title: 'Next Hearing (from Court Portal)',
      body: 'Hearing',
      billable: false,
      createdAt: now,
      eventAt: DateTime(2027, 1, 27),
    ),
    MatterStoryRecord(
      id: 'demo-note',
      matterId: matter.id,
      kind: 'note',
      title: 'This is a dummy recording.',
      body: 'Your note · Sample entry',
      billable: false,
      createdAt: DateTime(2026, 12, 26),
    ),
    MatterStoryRecord(
      id: 'demo-interview',
      matterId: matter.id,
      kind: 'note',
      title: 'Interview completed · Sample case note',
      body: 'Demo only: intake summary, follow-up questions, and documents to collect.',
      billable: false,
      createdAt: DateTime(2026, 12, 26),
    ),
    MatterStoryRecord(
      id: 'demo-doc',
      matterId: matter.id,
      kind: 'document',
      title: 'Research: approve plan · draft it',
      body: 'Sample document activity for $other.',
      billable: false,
      createdAt: DateTime(2026, 12, 26),
    ),
  ];
}

bool _matches(Object item, String filter) => switch (filter) {
  'Orders' => _kind(item) == 'order',
  'Hearings' => _kind(item) == 'hearing',
  'Notes' => _kind(item) == 'note',
  'Docs' => _kind(item) == 'document',
  _ => true,
};

String _kind(Object item) => item is MatterStoryRecord ? item.kind : 'note';
String _title(Object item) => item is MatterStoryRecord ? item.title : '';
String _body(Object item) => item is MatterStoryRecord ? (item.body ?? '') : '';
bool _isBillable(Object item) => item is MatterStoryRecord && item.billable;
DateTime _date(Object item) => item is MatterStoryRecord
    ? (item.eventAt ?? item.createdAt)
    : DateTime.now();
String _kindLabel(String kind) => switch (kind) {
  'hearing' => 'Hearing',
  'order' => 'Order',
  'document' => 'Document',
  _ => 'Your note',
};
String _month(DateTime date) => const [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
][date.month - 1];
String _dateLabel(DateTime date) => '${date.day} ${_month(date)} ${date.year}';
String _opponent(String title, String clientName) {
  final parts = title.split(RegExp(r'\s+v\.?\s+', caseSensitive: false));
  if (parts.length > 1) {
    final opponent = parts.last.trim();
    if (opponent.toLowerCase() != clientName.toLowerCase()) return opponent;
    final petitioner = parts.first.trim();
    if (petitioner.toLowerCase() != clientName.toLowerCase()) return petitioner;
  }
  return 'Opposing party';
}
