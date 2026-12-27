import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/api_client.dart';

class MatterContactsTab extends ConsumerWidget {
  const MatterContactsTab({super.key, required this.matter});
  final MatterDetail matter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(matterContactsProvider(matter.id));
    return contacts.when(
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
      data: (records) {
        final byKind = {for (final record in records) record.kind: record};
        final client =
            byKind['client'] ??
            _contact(
              matter,
              'client',
              name: matter.client.name,
              phone: matter.client.phone,
              email: matter.client.email,
            );
        final opposing =
            byKind['opposing_party'] ??
            _contact(
              matter,
              'opposing_party',
              name: _opponent(matter.title, matter.client.name),
            );
        final judge =
            byKind['judge'] ??
            _contact(
              matter,
              'judge',
              name: '1-SESSIONS JUDGE',
              court: matter.court,
            );

        final main = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ContactsNotice(),
            const SizedBox(height: 18),
            _ContactsGroup(
              title: 'ON YOUR SIDE',
              child: _ContactEditorCard(
                matter: matter,
                record: client,
                title: 'CLIENT',
                icon: Icons.person_outline,
                fields: _clientFields,
                onSaved: () =>
                    ref.invalidate(matterContactsProvider(matter.id)),
              ),
            ),
            const SizedBox(height: 22),
            _ContactsGroup(
              title: 'ON THE OTHER SIDE',
              child: _ContactEditorCard(
                matter: matter,
                record: opposing,
                title: 'OPPOSING PARTY',
                icon: Icons.balance_outlined,
                fields: _opposingFields,
                onSaved: () =>
                    ref.invalidate(matterContactsProvider(matter.id)),
              ),
            ),
            const SizedBox(height: 22),
            _ContactsGroup(
              title: 'ON THE BENCH',
              child: _ContactEditorCard(
                matter: matter,
                record: judge,
                title: 'JUDGE',
                icon: Icons.gavel_outlined,
                fields: _judgeFields,
                onSaved: () =>
                    ref.invalidate(matterContactsProvider(matter.id)),
              ),
            ),
          ],
        );
        final sidebar = _ContactsSidebar(
          matter: matter,
          opposingName: opposing.name,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 980) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [main, const SizedBox(height: 24), sidebar],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: main),
                const SizedBox(width: 26),
                Expanded(flex: 3, child: sidebar),
              ],
            );
          },
        );
      },
    );
  }
}

class _ContactEditorCard extends ConsumerStatefulWidget {
  const _ContactEditorCard({
    required this.matter,
    required this.record,
    required this.title,
    required this.icon,
    required this.fields,
    required this.onSaved,
  });
  final MatterDetail matter;
  final MatterContactRecord record;
  final String title;
  final IconData icon;
  final List<_ContactField> fields;
  final VoidCallback onSaved;

  @override
  ConsumerState<_ContactEditorCard> createState() => _ContactEditorCardState();
}

class _ContactEditorCardState extends ConsumerState<_ContactEditorCard> {
  late Map<String, TextEditingController> controllers;
  bool editing = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _createControllers();
  }

  @override
  void didUpdateWidget(covariant _ContactEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.record != widget.record && !editing) _resetControllers();
  }

  void _createControllers() {
    controllers = {
      for (final field in widget.fields)
        field.key: TextEditingController(
          text: _contactValue(widget.record, field.key) ?? '',
        ),
    };
  }

  void _resetControllers() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    _createControllers();
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void startEditing() {
    _resetControllers();
    setState(() => editing = true);
  }

  void cancelEditing() {
    _resetControllers();
    setState(() => editing = false);
  }

  Future<void> save() async {
    final name = controllers['name']?.text.trim() ?? '';
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Name is required.')));
      return;
    }
    setState(() => saving = true);
    try {
      await ref
          .read(apiClientProvider)
          .updateMatterContact(
            matterId: widget.matter.id,
            kind: widget.record.kind,
            name: name,
            counsel: _controllerText('counsel'),
            phone: _controllerText('phone'),
            email: _controllerText('email'),
            address: _controllerText('address'),
            notes: _controllerText('notes'),
            court: _controllerText('court'),
            courtRoom: _controllerText('court_room'),
          );
      if (!mounted) return;
      setState(() => editing = false);
      widget.onSaved();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Contact details saved.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String? _controllerText(String key) {
    final value = controllers[key]?.text.trim();
    return value == null || value.isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 13, 16, 12),
          child: Row(
            children: [
              Icon(widget.icon, size: 19, color: const Color(0xFF737373)),
              const SizedBox(width: 10),
              Text(
                widget.title,
                style: const TextStyle(
                  color: Color(0xFF5A5A5A),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .3,
                ),
              ),
              const Spacer(),
              if (editing) ...[
                TextButton(
                  onPressed: saving ? null : cancelEditing,
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 4),
                FilledButton.icon(
                  onPressed: saving ? null : save,
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(saving ? 'Saving…' : 'Save'),
                ),
              ] else
                TextButton.icon(
                  onPressed: startEditing,
                  style: TextButton.styleFrom(foregroundColor: muted),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFF0F1F2)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 15),
          child: Column(
            children: [
              for (var i = 0; i < widget.fields.length; i++) ...[
                _ContactValueRow(
                  field: widget.fields[i],
                  value: _contactValue(widget.record, widget.fields[i].key),
                  controller: controllers[widget.fields[i].key]!,
                  editing: editing,
                ),
                if (i != widget.fields.length - 1) const SizedBox(height: 8),
              ],
              if (widget.record.kind == 'client') ...[
                const SizedBox(height: 10),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Numbers here are used for reminders on this matter only.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _ContactValueRow extends StatelessWidget {
  const _ContactValueRow({
    required this.field,
    required this.value,
    required this.controller,
    required this.editing,
  });
  final _ContactField field;
  final String? value;
  final TextEditingController controller;
  final bool editing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Icon(field.icon, size: 18, color: const Color(0xFF929292)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                field.label.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF939393),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .25,
                ),
              ),
              const SizedBox(height: 2),
              if (editing)
                TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: field.multiline ? 3 : 1,
                  decoration: InputDecoration(
                    hintText: field.hint,
                    isDense: true,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                  ),
                )
              else
                Text(
                  value?.isNotEmpty == true ? value! : field.hint,
                  style: TextStyle(
                    color: value?.isNotEmpty == true
                        ? const Color(0xFF202020)
                        : const Color(0xFFB8B8B8),
                    fontSize: 14,
                    fontStyle: value?.isNotEmpty == true
                        ? FontStyle.normal
                        : FontStyle.italic,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ContactsNotice extends StatelessWidget {
  const _ContactsNotice();
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8F4),
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Row(
      children: [
        Icon(Icons.info_outline, size: 18, color: orange),
        SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: TextStyle(color: Color(0xFF5C5C5C), fontSize: 13),
              children: [
                TextSpan(text: 'Nyra uses these details for '),
                TextSpan(
                  text: '/email',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: ', '),
                TextSpan(
                  text: '/draft',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: ', and general context. Click any card to edit.',
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ContactsGroup extends StatelessWidget {
  const _ContactsGroup({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10),
        child: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF999999),
            fontSize: 11,
            letterSpacing: .7,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      child,
    ],
  );
}

class _ContactsSidebar extends StatelessWidget {
  const _ContactsSidebar({required this.matter, required this.opposingName});
  final MatterDetail matter;
  final String opposingName;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SidebarTitle('KEY FACTS'),
      const SizedBox(height: 10),
      _SidebarCard(
        child: Column(
          children: [
            _SidebarFact('Client', matter.client.name),
            _SidebarFact(
              'Forum',
              matter.court ?? 'Not provided',
              detail: matter.court == null ? null : 'Court',
            ),
            const _SidebarFact(
              'Provision',
              'Bharatiya Nagarik Suraksha Sanhita',
              detail: '§ 438',
            ),
            _SidebarFact('Opposing', opposingName),
          ],
        ),
      ),
      const SizedBox(height: 24),
      const _SidebarTitle('PEOPLE'),
      const SizedBox(height: 10),
      _SidebarCard(
        child: Column(
          children: [
            _SidebarPerson(
              name: matter.client.name,
              role: 'Client',
              initials: initialsFor(matter.client.name),
              client: true,
            ),
            const Divider(height: 24, color: Color(0xFFE8ECE9)),
            _SidebarPerson(
              name: opposingName,
              role: 'Opposing party',
              initials: initialsFor(opposingName),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SidebarTitle extends StatelessWidget {
  const _SidebarTitle(this.text);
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

class _SidebarCard extends StatelessWidget {
  const _SidebarCard({required this.child});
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

class _SidebarFact extends StatelessWidget {
  const _SidebarFact(this.label, this.value, {this.detail});
  final String label;
  final String value;
  final String? detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 68,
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

class _SidebarPerson extends StatelessWidget {
  const _SidebarPerson({
    required this.name,
    required this.role,
    required this.initials,
    this.client = false,
  });
  final String name;
  final String role;
  final String initials;
  final bool client;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: client
              ? const Color(0xFFFFF0E8)
              : const Color(0xFFF0F1F2),
          foregroundColor: client ? orange : muted,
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
    ),
  );
}

class _ContactField {
  const _ContactField(
    this.key,
    this.label,
    this.hint,
    this.icon, {
    this.multiline = false,
  });
  final String key;
  final String label;
  final String hint;
  final IconData icon;
  final bool multiline;
}

const _clientFields = [
  _ContactField('name', 'Name', 'Add name', Icons.person_outline),
  _ContactField('phone', 'Phone', 'Add phone', Icons.call_outlined),
  _ContactField('email', 'Email', 'Add email', Icons.mail_outline),
  _ContactField(
    'address',
    'Address',
    'Add address',
    Icons.location_on_outlined,
  ),
  _ContactField(
    'notes',
    'Notes',
    'Add notes',
    Icons.description_outlined,
    multiline: true,
  ),
];
const _opposingFields = [
  _ContactField('name', 'Name', 'Add opposing party', Icons.person_outline),
  _ContactField('counsel', 'Counsel', 'Add counsel', Icons.balance_outlined),
  _ContactField('phone', 'Phone', 'Add phone', Icons.call_outlined),
  _ContactField('email', 'Email', 'Add email', Icons.mail_outline),
  _ContactField(
    'notes',
    'Notes',
    'Add notes',
    Icons.description_outlined,
    multiline: true,
  ),
];
const _judgeFields = [
  _ContactField('name', 'Name', 'Add judge name', Icons.person_outline),
  _ContactField('court', 'Court', 'Add court', Icons.gavel_outlined),
  _ContactField(
    'court_room',
    'Court room',
    'Add court room',
    Icons.location_on_outlined,
  ),
  _ContactField(
    'notes',
    'Notes',
    'Add notes',
    Icons.description_outlined,
    multiline: true,
  ),
];

MatterContactRecord _contact(
  MatterDetail matter,
  String kind, {
  required String name,
  String? phone,
  String? email,
  String? court,
}) => MatterContactRecord(
  id: 'demo-$kind',
  matterId: matter.id,
  kind: kind,
  name: name,
  phone: phone,
  email: email,
  court: court,
);

String? _contactValue(MatterContactRecord contact, String key) => switch (key) {
  'name' => contact.name,
  'counsel' => contact.counsel,
  'phone' => contact.phone,
  'email' => contact.email,
  'address' => contact.address,
  'notes' => contact.notes,
  'court' => contact.court,
  'court_room' => contact.courtRoom,
  _ => null,
};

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
