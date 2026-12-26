import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/client_row.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/record_widgets.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/api_client.dart';
import 'matter_story_tab.dart';

class MatterDetailPage extends ConsumerStatefulWidget {
  const MatterDetailPage({super.key, required this.matterId});
  final String matterId;

  @override
  ConsumerState<MatterDetailPage> createState() => _MatterDetailPageState();
}

class _MatterDetailPageState extends ConsumerState<MatterDetailPage> {
  String selectedTab = 'Overview';

  static const tabs = [
    'Overview',
    'Story',
    'Files',
    'Billing',
    'Drafts',
    'Tasks',
    'Playbook',
    'Contacts',
  ];

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(matterDetailProvider(widget.matterId));
    return PageFrame(
      title: detail.valueOrNull?.title ?? 'Matter details',
      subtitle: detail.valueOrNull?.caseNumber ?? 'Case workspace',
      action: OutlinedButton.icon(
        onPressed: () => context.go('/matters'),
        icon: const Icon(Icons.arrow_back, size: 16),
        label: const Text('All matters'),
      ),
      child: detail.when(
        loading: () => const LoadingRecords(),
        error: (error, _) => RecordError(message: apiErrorMessage(error)),
        data: (matter) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    matter.title,
                    style: TextStyle(
                      color: ink,
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.ios_share_outlined, size: 16),
                  label: const Text('Share with client'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(status: matter.status),
                if (matter.matterType?.isNotEmpty == true)
                  Text(
                    matter.matterType!,
                    style: const TextStyle(color: muted),
                  ),
                if (matter.caseNumber?.isNotEmpty == true)
                  Text(
                    matter.caseNumber!,
                    style: const TextStyle(color: muted),
                  ),
                if (matter.court?.isNotEmpty == true)
                  Text(matter.court!, style: const TextStyle(color: muted)),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8F2),
                border: Border.all(color: const Color(0xFFF5D7C2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    color: Color(0xFFB45C24),
                    size: 19,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'No hearing date recorded',
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    'Calendar tracking is coming next',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final tab in tabs)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: TextButton(
                        onPressed: () => setState(() => selectedTab = tab),
                        style: TextButton.styleFrom(
                          foregroundColor: selectedTab == tab ? forest : muted,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(7),
                            ),
                          ),
                          side: selectedTab == tab
                              ? const BorderSide(color: forest)
                              : BorderSide.none,
                        ),
                        child: Text(tab),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 18),
            if (selectedTab == 'Overview')
              _MatterOverview(matter: matter)
            else if (selectedTab == 'Story')
              MatterStoryTab(matter: matter)
            else
              SectionCard(
                title: selectedTab,
                child: EmptyRecords(
                  icon: switch (selectedTab) {
                    'Files' => Icons.description_outlined,
                    'Tasks' => Icons.checklist_outlined,
                    'Contacts' => Icons.people_outline,
                    _ => Icons.inbox_outlined,
                  },
                  title: '$selectedTab are not set up yet',
                  detail: 'This workspace section will be available as CounselOS adds matter collaboration tools.',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MatterOverview extends StatelessWidget {
  const _MatterOverview({required this.matter});
  final MatterDetail matter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 900;
      final main = Column(
        children: [
          const _CourtDataCard(),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Hearings',
            trailing: const Icon(
              Icons.calendar_month_outlined,
              color: muted,
              size: 18,
            ),
            child: const EmptyRecords(
              icon: Icons.event_available_outlined,
              title: 'No hearing dates yet',
              detail: 'Hearing dates will appear here when they are added to this matter.',
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Deadlines',
            child: const EmptyRecords(
              icon: Icons.schedule_outlined,
              title: 'No deadlines yet',
              detail: 'Track matter deadlines here once task and calendar tools are available.',
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Documents',
            child: const EmptyRecords(
              icon: Icons.description_outlined,
              title: 'No matter documents yet',
              detail: 'Documents added to this matter will be organized here.',
            ),
          ),
        ],
      );
      final side = Column(
        children: [
          SectionCard(
            title: 'Team access',
            child: const EmptyRecords(
              icon: Icons.group_outlined,
              title: 'No teammates assigned',
              detail: 'Team assignments will be managed from this panel.',
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Client',
            child: ClientRow(
              name: matter.client.name,
              detail: [matter.client.email, matter.client.phone]
                  .whereType<String>()
                  .where((value) => value.isNotEmpty)
                  .join(' · '),
              initials: initialsFor(matter.client.name),
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Matter notes',
            child: const EmptyRecords(
              icon: Icons.sticky_note_2_outlined,
              title: 'No notes yet',
              detail: 'Notes and updates for this matter will show here.',
            ),
          ),
        ],
      );
      if (!wide) {
        return Column(children: [main, const SizedBox(height: 14), side]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 7, child: main),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: side),
        ],
      );
    },
  );
}

class _CourtDataCard extends StatelessWidget {
  const _CourtDataCard();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE2E6EA)),
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 14,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F4F6),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.account_balance_outlined,
                  color: Color(0xFF7A8795),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Court Data',
                style: TextStyle(
                  color: Color(0xFF4C5562),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4F6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'DISTRICT COURT',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF596575),
                      fontSize: 10,
                      letterSpacing: .3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.sync, color: Color(0xFF98A2AF), size: 19),
              const SizedBox(width: 10),
              const Icon(
                Icons.keyboard_arrow_up,
                color: Color(0xFFB0B7C0),
                size: 21,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFEEF0F2)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.sync, size: 14, color: Color(0xFFA1A8B0)),
                  SizedBox(width: 6),
                  Text(
                    'Last refreshed · 23 hours ago',
                    style: TextStyle(color: Color(0xFF999FA7), fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 650 ? 2 : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 24) / columns;
                  final fields = <(String, String)>[
                    ('CNR Number', 'WBSP010126992026'),
                    ('Case Number', '365/2026'),
                    ('Filing Number', '6077/2026'),
                    ('Registration Number', '365/2026'),
                    ('Case Type', 'CRIMINAL MOTION'),
                  ];
                  return Wrap(
                    spacing: 24,
                    runSpacing: 22,
                    children: [
                      for (final field in fields)
                        SizedBox(
                          width: width,
                          child: _CourtDataValue(
                            label: field.$1,
                            value: field.$2,
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFCF4),
                  border: Border.all(color: const Color(0xFFFFE9A6)),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 600 ? 2 : 1;
                    final width =
                        (constraints.maxWidth - (columns - 1) * 16) / columns;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 14,
                      children: [
                        SizedBox(
                          width: width,
                          child: const _CourtDataValue(
                            label: 'Under Act',
                            value: 'Bharatiya Nagarik Suraksha Sanhita',
                            accent: true,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: const _CourtDataValue(
                            label: 'Under Section',
                            value: '438',
                            accent: true,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE8EBEF)),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 600 ? 2 : 1;
                    final width =
                        (constraints.maxWidth - (columns - 1) * 16) / columns;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 18,
                      children: [
                        SizedBox(
                          width: width,
                          child: const _CourtDataValue(
                            label: 'Filed',
                            value: '03-09-2026',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: const _CourtDataValue(
                            label: 'Registered',
                            value: '03-09-2026',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: const _CourtDataValue(
                            label: 'First Hearing',
                            value: '03rd September 2026',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9F8),
                  border: Border.all(color: const Color(0xFFE5E8E7)),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_balance_outlined,
                      size: 20,
                      color: Color(0xFF98A2AF),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'District and Sessions Judge, Alipur, South 24 Pgs',
                            style: const TextStyle(
                              color: ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            '53-SESSIONS JUDGE',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: Color(0xFF98A2AF),
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'NEXT HEARING',
                    style: TextStyle(
                      color: Color(0xFF98A2AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    '27th January 2027',
                    style: TextStyle(
                      color: muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Divider(height: 1, color: Color(0xFFEEF0F2)),
              ),
              const SizedBox(height: 15),
              const Row(
                children: [
                  Icon(
                    Icons.people_outline,
                    color: Color(0xFF84909D),
                    size: 19,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'KEY PARTIES',
                    style: TextStyle(
                      color: Color(0xFF626D7B),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 600 ? 2 : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 16) / columns;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    children: [
                      SizedBox(
                        width: width,
                        child: const _CourtPartyCard(
                          role: 'PETITIONER(S)',
                          name: 'AYAN DASGUPTA',
                          advocate: 'JAMILA KHATUN',
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: const _CourtPartyCard(
                          role: 'RESPONDENT(S)',
                          name: 'MOUSUMI DASGUPTA',
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton.icon(
                  onPressed: null,
                  icon: Icon(Icons.sync, size: 17),
                  label: Text('Refresh court data'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CourtPartyCard extends StatelessWidget {
  const _CourtPartyCard({
    required this.role,
    required this.name,
    this.advocate,
  });
  final String role;
  final String name;
  final String? advocate;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 132),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE8EBEF)),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          role,
          style: const TextStyle(
            color: Color(0xFF98A2AF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          style: const TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (advocate != null) ...[
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE8EBEF)),
          const SizedBox(height: 8),
          const Text(
            'Advocate(s)',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 3),
          Text(
            advocate!,
            style: const TextStyle(
              color: Color(0xFF53625A),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    ),
  );
}

class _CourtDataValue extends StatelessWidget {
  const _CourtDataValue({
    required this.label,
    required this.value,
    this.accent = false,
  });
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: TextStyle(
          color: accent ? const Color(0xFFB84D00) : const Color(0xFF6D7888),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        value,
        style: TextStyle(
          color: value == 'Not provided' ? muted : ink,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
