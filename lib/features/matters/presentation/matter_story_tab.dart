import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/api_client.dart';

class MatterStoryTab extends ConsumerStatefulWidget {
  const MatterStoryTab({
    super.key,
    required this.matter,
    required this.onOpenContacts,
  });
  final MatterDetail matter;
  final VoidCallback onOpenContacts;

  @override
  ConsumerState<MatterStoryTab> createState() => _MatterStoryTabState();
}

class _MatterStoryTabState extends ConsumerState<MatterStoryTab> {
  static const filters = ['All', 'Orders', 'Hearings', 'Notes', 'Docs'];
  String selectedFilter = 'All';
  final noteController = TextEditingController();
  final noteFocusNode = FocusNode();
  bool showNoteComposer = false;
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
      setState(() {
        billable = false;
        showNoteComposer = false;
      });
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
    final hearing = await showDialog<_HearingFormData>(
      context: context,
      builder: (_) => const _ScheduleHearingDialog(),
    );
    if (hearing == null) return;
    final hearingDate = DateTime(
      hearing.date.year,
      hearing.date.month,
      hearing.date.day,
      hearing.time?.hour ?? 0,
      hearing.time?.minute ?? 0,
    );
    try {
      await ref
          .read(apiClientProvider)
          .createMatterStory(
            matterId: widget.matter.id,
            kind: 'hearing',
            title: hearing.description,
            hearingType: hearing.type,
            court: hearing.court,
            eventAt: hearingDate,
          );
      ref.invalidate(matterStoryProvider(widget.matter.id));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
      }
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
          final side = _StorySidebar(
            matter: widget.matter,
            onOpenContacts: widget.onOpenContacts,
          );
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
              onPressed: () {
                setState(() => showNoteComposer = true);
                noteFocusNode.requestFocus();
              },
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
        if (showNoteComposer) ...[
          _NoteComposer(
            controller: noteController,
            focusNode: noteFocusNode,
            billable: billable,
            saving: saving,
            onTextChanged: () => setState(() {}),
            onBillableChanged: (value) => setState(() => billable = value),
            onSave: saveNote,
            onHide: () => setState(() => showNoteComposer = false),
          ),
          const SizedBox(height: 18),
        ],
        if (demo)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8F2),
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

class _HearingFormData {
  const _HearingFormData({
    required this.date,
    required this.description,
    required this.type,
    this.time,
    this.court,
  });
  final DateTime date;
  final TimeOfDay? time;
  final String description;
  final String? type;
  final String? court;
}

class _ScheduleHearingDialog extends StatefulWidget {
  const _ScheduleHearingDialog();

  @override
  State<_ScheduleHearingDialog> createState() => _ScheduleHearingDialogState();
}

class _ScheduleHearingDialogState extends State<_ScheduleHearingDialog> {
  static const hearingTypes = [
    'Admission',
    'Arguments',
    'Cross Examination',
    'Evidence',
    'Final Hearing',
    'Interim Application',
    'Miscellaneous',
  ];

  final descriptionController = TextEditingController();
  final courtController = TextEditingController();
  DateTime? date;
  TimeOfDay? time;
  String? hearingType;

  @override
  void dispose() {
    descriptionController.dispose();
    courtController.dispose();
    super.dispose();
  }

  bool get canSchedule =>
      date != null && descriptionController.text.trim().isNotEmpty;

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => date = picked);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => time = picked);
  }

  void submit() {
    if (!canSchedule) return;
    Navigator.of(context).pop(
      _HearingFormData(
        date: date!,
        time: time,
        description: descriptionController.text.trim(),
        type: hearingType,
        court: courtController.text.trim().isEmpty
            ? null
            : courtController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 806),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 23, 22, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Schedule Hearing',
                        style: TextStyle(
                          color: ink,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Add a court hearing or conference',
                        style: TextStyle(color: muted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Color(0xFF98A2AF)),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F1F3)),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 560;
                      final width = isWide
                          ? (constraints.maxWidth - 18) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 18,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: width,
                            child: _HearingField(
                              label: 'Date *',
                              value: date == null ? '' : _dateInputLabel(date!),
                              hint: 'dd/mm/yyyy',
                              icon: Icons.calendar_today_outlined,
                              onTap: pickDate,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _HearingField(
                              label: 'Time (optional)',
                              value: time?.format(context) ?? '',
                              hint: '--:-- --',
                              icon: Icons.access_time,
                              onTap: pickTime,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _HearingLabel('Description *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descriptionController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'e.g., Final arguments hearing',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 560;
                      final width = isWide
                          ? (constraints.maxWidth - 18) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 18,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: width,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _HearingLabel('Hearing Type'),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: hearingType,
                                  hint: const Text('Select type'),
                                  isExpanded: true,
                                  items: [
                                    for (final type in hearingTypes)
                                      DropdownMenuItem(
                                        value: type,
                                        child: Text(type),
                                      ),
                                  ],
                                  onChanged: (value) => setState(() {
                                    hearingType = value;
                                  }),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _HearingLabel('Court'),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: courtController,
                                  decoration: const InputDecoration(
                                    hintText: 'e.g., Court Room 12',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF4B5565),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 15,
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 220,
                        child: FilledButton.icon(
                          onPressed: canSchedule ? submit : null,
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: const Text('Schedule'),
                          style: FilledButton.styleFrom(
                            backgroundColor: forest,
                            disabledBackgroundColor: const Color(0xFF666666),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HearingLabel extends StatelessWidget {
  const _HearingLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF344054),
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _HearingField extends StatelessWidget {
  const _HearingField({
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final String value;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _HearingLabel(label),
      const SizedBox(height: 6),
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: InputDecorator(
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value.isEmpty ? hint : value,
                  style: TextStyle(
                    color: value.isEmpty ? const Color(0xFF667085) : ink,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: const Color(0xFF344054)),
            ],
          ),
        ),
      ),
    ],
  );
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
    required this.onHide,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool billable;
  final bool saving;
  final VoidCallback onTextChanged;
  final ValueChanged<bool> onBillableChanged;
  final VoidCallback onSave;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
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
              IconButton(
                tooltip: 'Hide note',
                onPressed: onHide,
                icon: const Icon(Icons.close, color: muted, size: 19),
              ),
            ],
          ),
        ),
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
                style: FilledButton.styleFrom(backgroundColor: forest),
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
  const _StorySidebar({required this.matter, required this.onOpenContacts});
  final MatterDetail matter;
  final VoidCallback onOpenContacts;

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
        Row(
          children: [
            const Expanded(child: _SideHeading('PEOPLE')),
            TextButton(
              onPressed: onOpenContacts,
              style: TextButton.styleFrom(
                foregroundColor: forest,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('View'),
            ),
          ],
        ),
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
              const Divider(height: 24, color: Color(0xFFE8ECE9), thickness: 1),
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
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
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
String _body(Object item) {
  if (item is! MatterStoryRecord) return '';
  if (item.body?.isNotEmpty == true) return item.body!;
  return [
    item.hearingType,
    item.court,
  ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
}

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
String _dateInputLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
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
