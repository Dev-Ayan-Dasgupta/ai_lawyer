import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/record_widgets.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/api_client.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).session;
    final matters = ref.watch(mattersProvider);
    final clients = ref.watch(clientsProvider);
    final firstName = user?.name.split(' ').first ?? 'there';
    return PageFrame(
      title: 'Good morning, $firstName',
      subtitle: 'Here’s what’s happening across your practice today.',
      action: FilledButton.icon(
        onPressed: () => context.go('/matters'),
        icon: const Icon(Icons.add, size: 17),
        label: const Text('New matter'),
        style: FilledButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        ),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final count = c.maxWidth > 850
                  ? 4
                  : c.maxWidth > 520
                  ? 2
                  : 1;
              final width = (c.maxWidth - (count - 1) * 13) / count;
              return Wrap(
                spacing: 13,
                runSpacing: 13,
                children: [
                  _MetricCard(
                    width: width,
                    title: 'Active matters',
                    value: matters.when(
                      data: (items) => '${items.length}',
                      loading: () => '…',
                      error: (_, _) => '—',
                    ),
                    change: 'In your firm',
                    icon: Icons.folder_open_outlined,
                    color: const Color(0xFFEAF2EC),
                  ),
                  _MetricCard(
                    width: width,
                    title: 'Upcoming hearings',
                    value: '—',
                    change: 'Calendar setup next',
                    icon: Icons.event_available_outlined,
                    color: const Color(0xFFF5EFE2),
                  ),
                  _MetricCard(
                    width: width,
                    title: 'Open tasks',
                    value: '—',
                    change: 'Task tracking next',
                    icon: Icons.checklist_rounded,
                    color: const Color(0xFFEAF0F7),
                  ),
                  _MetricCard(
                    width: width,
                    title: 'Active clients',
                    value: clients.when(
                      data: (items) => '${items.length}',
                      loading: () => '…',
                      error: (_, _) => '—',
                    ),
                    change: 'Across your firm',
                    icon: Icons.groups_2_outlined,
                    color: const Color(0xFFF3EBF5),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final narrow = c.maxWidth < 760;
              final main = Column(
                children: [
                  SectionCard(
                    title: 'Upcoming hearings',
                    trailing: TextButton(
                      onPressed: () => context.go('/calendar'),
                      child: const Text('View calendar'),
                    ),
                    child: const EmptyRecords(
                      icon: Icons.event_available_outlined,
                      title: 'No hearing dates yet',
                      detail:
                          'Calendar and hearing tracking will be added next.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Recent matters',
                    trailing: TextButton(
                      onPressed: () => context.go('/matters'),
                      child: const Text('All matters'),
                    ),
                    child: const _MatterTable(),
                  ),
                ],
              );
              final side = Column(
                children: [
                  SectionCard(
                    title: 'Your day',
                    trailing: const Icon(
                      Icons.more_horiz,
                      color: Color(0xFF87938B),
                    ),
                    child: const EmptyRecords(
                      icon: Icons.checklist_rounded,
                      title: 'No tasks scheduled',
                      detail: 'Your daily task list will appear here.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: const Color(0xFF204F3D),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 17,
                              color: Color(0xFFB5D7BA),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'AI workspace',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Get a head start on your legal work.',
                          style: TextStyle(
                            color: Color(0xFFD1E1D5),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: () => context.go('/ai'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFF729581)),
                            padding: const EdgeInsets.symmetric(horizontal: 13),
                          ),
                          child: const Text(
                            'Open workspace',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
              return narrow
                  ? Column(children: [main, const SizedBox(height: 16), side])
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: main),
                        const SizedBox(width: 17),
                        Expanded(flex: 4, child: side),
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.color,
  });
  final double width;
  final String title, value, change;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE9EDE9)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF748078),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: forest),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            color: ink,
            fontSize: 27,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          change,
          style: const TextStyle(color: Color(0xFF87938B), fontSize: 11),
        ),
      ],
    ),
  );
}

class _MatterTable extends ConsumerWidget {
  const _MatterTable();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matters = ref.watch(mattersProvider);
    final clients = ref.watch(clientsProvider);
    return matters.when(
      loading: () => const LoadingRecords(),
      error: (error, _) => RecordError(message: apiErrorMessage(error)),
      data: (records) {
        if (records.isEmpty) {
          return const EmptyRecords(
            icon: Icons.folder_open_outlined,
            title: 'No matters yet',
            detail: 'Create your first matter to see it here.',
          );
        }
        final clientNames = {
          for (final client in clients.valueOrNull ?? <ClientRecord>[])
            client.id: client.name,
        };
        final recent = records.take(4).toList();
        return Column(
          children: [
            for (var index = 0; index < recent.length; index++) ...[
              if (index > 0) const Divider(height: 1),
              _MatterRow(
                initials: initialsFor(
                  clientNames[recent[index].clientId] ?? 'M',
                ),
                name: recent[index].title,
                type: [
                  if (recent[index].caseNumber?.isNotEmpty == true)
                    recent[index].caseNumber,
                  if (recent[index].court?.isNotEmpty == true)
                    recent[index].court,
                  if (clientNames[recent[index].clientId] != null)
                    clientNames[recent[index].clientId],
                ].join(' · '),
                status: recent[index].status,
                tint: const Color(0xFFE9F1EB),
                onTap: () => context.go('/matters/${recent[index].id}'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _MatterRow extends StatelessWidget {
  const _MatterRow({
    required this.initials,
    required this.name,
    required this.type,
    required this.status,
    required this.tint,
    this.onTap,
  });
  final String initials, name, type, status;
  final Color tint;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: tint,
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: 9,
                color: ink,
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
                  style: const TextStyle(
                    color: Color(0xFF87938B),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF4EE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: const TextStyle(
                color: forest,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
