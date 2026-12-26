import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

void main() => runApp(const ProviderScope(child: CounselApp()));

const ink = Color(0xFF17251F);
const forest = Color(0xFF205B45);
const canvas = Color(0xFFF7F8F5);

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardPage()),
          GoRoute(path: '/matters', builder: (_, _) => const MattersPage()),
          GoRoute(path: '/clients', builder: (_, _) => const ClientsPage()),
          GoRoute(path: '/calendar', builder: (_, _) => const CalendarPage()),
          GoRoute(path: '/ai', builder: (_, _) => const AiPage()),
        ],
      ),
    ],
  ),
);

class CounselApp extends ConsumerWidget {
  const CounselApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'CounselOS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: forest,
        surface: Colors.white,
      ),
      fontFamily: 'Arial',
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: ink,
          fontSize: 25,
          fontWeight: FontWeight.w700,
          letterSpacing: -.6,
        ),
        titleLarge: TextStyle(
          color: ink,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: ink,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(color: Color(0xFF53625A), fontSize: 13),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE6EAE5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE6EAE5)),
        ),
      ),
    ),
    routerConfig: ref.watch(routerProvider),
  );
}

class NavItem {
  const NavItem(this.label, this.path, this.icon);
  final String label, path;
  final IconData icon;
}

const navItems = [
  NavItem('Overview', '/', Icons.grid_view_rounded),
  NavItem('Matters', '/matters', Icons.folder_outlined),
  NavItem('Clients', '/clients', Icons.people_outline_rounded),
  NavItem('Calendar', '/calendar', Icons.calendar_month_outlined),
  NavItem('AI workspace', '/ai', Icons.auto_awesome_outlined),
];

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      drawer: wide ? null : Drawer(child: _Sidebar(location: location)),
      body: Row(
        children: [
          if (wide) SizedBox(width: 244, child: _Sidebar(location: location)),
          Expanded(
            child: Column(
              children: [
                _TopBar(compact: !wide),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.location});
  final String location;
  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFFCFDFB),
    padding: const EdgeInsets.fromLTRB(18, 25, 14, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.balance_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'CounselOS',
              style: TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Padding(
          padding: EdgeInsets.only(left: 11, bottom: 10),
          child: Text(
            'WORKSPACE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              color: Color(0xFF8A968E),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...navItems.map((item) {
          final selected = item.path == location;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: () {
                context.go(item.path);
                if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFEAF2EC)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 18,
                      color: selected ? forest : const Color(0xFF6F7B73),
                    ),
                    const SizedBox(width: 11),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 13,
                        color: selected ? forest : const Color(0xFF53625A),
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F5F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, color: forest, size: 18),
              SizedBox(height: 9),
              Text(
                'Your practice, in one place',
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Matter data is private to your firm.',
                style: TextStyle(color: Color(0xFF738078), fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Divider(color: Color(0xFFE9ECE8)),
        const ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 3),
          leading: CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFFE3EEE5),
            child: Text(
              'AS',
              style: TextStyle(
                fontSize: 11,
                color: forest,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            'Aarav Sharma',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          subtitle: Text('Firm owner', style: TextStyle(fontSize: 11)),
        ),
      ],
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.compact});
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    height: 67,
    padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 30),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFEAEEEA))),
    ),
    child: Row(
      children: [
        if (compact)
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: ink),
            ),
          ),
        if (!compact)
          const Text(
            'Workspace',
            style: TextStyle(color: Color(0xFF839087), fontSize: 12),
          ),
        const Spacer(),
        if (!compact)
          SizedBox(
            width: 250,
            height: 38,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search matters, clients…',
                hintStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 17),
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: () {},
          tooltip: 'Notifications',
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Color(0xFF68766E),
            size: 20,
          ),
        ),
        const SizedBox(width: 4),
        const CircleAvatar(
          radius: 16,
          backgroundColor: Color(0xFFE3EEE5),
          child: Text(
            'AS',
            style: TextStyle(
              fontSize: 10,
              color: forest,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
  });
  final String title, subtitle;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final pad = constraints.maxWidth < 600 ? 16.0 : 30.0;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 25, pad, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pad < 17) ...[
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 5),
                  Text(subtitle),
                  if (action != null) ...[const SizedBox(height: 14), action!],
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 5),
                            Text(subtitle),
                          ],
                        ),
                      ),
                      ?action,
                    ],
                  ),
                const SizedBox(height: 25),
                child,
              ],
            ),
          ),
        ),
      );
    },
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Good morning, Aarav',
    subtitle: 'Here’s what’s happening across your practice today.',
    action: FilledButton.icon(
      onPressed: () => showCreateDialog(context, 'matter'),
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
                  value: '48',
                  change: '+4 this month',
                  icon: Icons.folder_open_outlined,
                  color: const Color(0xFFEAF2EC),
                ),
                _MetricCard(
                  width: width,
                  title: 'Upcoming hearings',
                  value: '6',
                  change: 'Next 7 days',
                  icon: Icons.event_available_outlined,
                  color: const Color(0xFFF5EFE2),
                ),
                _MetricCard(
                  width: width,
                  title: 'Open tasks',
                  value: '12',
                  change: '3 due today',
                  icon: Icons.checklist_rounded,
                  color: const Color(0xFFEAF0F7),
                ),
                _MetricCard(
                  width: width,
                  title: 'Active clients',
                  value: '31',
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
                _SectionCard(
                  title: 'Upcoming hearings',
                  trailing: TextButton(
                    onPressed: () => context.go('/calendar'),
                    child: const Text('View calendar'),
                  ),
                  child: Column(
                    children: const [
                      _HearingRow(
                        day: '27',
                        month: 'DEC',
                        title: 'Sharma v. State of Maharashtra',
                        court: 'Bombay High Court · Court 12',
                        time: '10:30 AM',
                      ),
                      Divider(height: 1),
                      _HearingRow(
                        day: '29',
                        month: 'DEC',
                        title: 'Mehta Industries v. Rao',
                        court: 'City Civil Court, Mumbai',
                        time: '11:00 AM',
                      ),
                      Divider(height: 1),
                      _HearingRow(
                        day: '30',
                        month: 'DEC',
                        title: 'Khan v. Municipal Corporation',
                        court: 'District Court, Pune',
                        time: '2:15 PM',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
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
                _SectionCard(
                  title: 'Your day',
                  trailing: const Icon(
                    Icons.more_horiz,
                    color: Color(0xFF87938B),
                  ),
                  child: const Column(
                    children: [
                      _AgendaRow(
                        time: '09:30',
                        title: 'Review case documents',
                        detail: 'Sharma v. State',
                        color: forest,
                      ),
                      _AgendaRow(
                        time: '11:00',
                        title: 'Client consultation',
                        detail: 'Priya Mehta · Office',
                        color: Color(0xFFB67B36),
                      ),
                      _AgendaRow(
                        time: '14:30',
                        title: 'Draft reply affidavit',
                        detail: 'Khan v. Municipal Corp.',
                        color: Color(0xFF54799B),
                      ),
                    ],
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE9EDE9)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 12, 12, 9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFEEF0ED)),
        child,
      ],
    ),
  );
}

class _HearingRow extends StatelessWidget {
  const _HearingRow({
    required this.day,
    required this.month,
    required this.title,
    required this.court,
    required this.time,
  });
  final String day, month, title, court, time;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Container(
          width: 42,
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                month,
                style: const TextStyle(
                  color: forest,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                day,
                style: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                court,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF839087), fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          time,
          style: const TextStyle(
            color: Color(0xFF647169),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _MatterTable extends StatelessWidget {
  const _MatterTable();
  @override
  Widget build(BuildContext context) => Column(
    children: const [
      _MatterRow(
        initials: 'RS',
        name: 'Sharma v. State of Maharashtra',
        type: 'Criminal · Bombay HC',
        status: 'Active',
        tint: Color(0xFFE9F1EB),
      ),
      Divider(height: 1),
      _MatterRow(
        initials: 'MI',
        name: 'Mehta Industries v. Rao',
        type: 'Commercial · City Civil',
        status: 'In progress',
        tint: Color(0xFFF4ECE1),
      ),
      Divider(height: 1),
      _MatterRow(
        initials: 'AK',
        name: 'Khan v. Municipal Corporation',
        type: 'Civil · District Court',
        status: 'Active',
        tint: Color(0xFFE9EDF4),
      ),
    ],
  );
}

class _MatterRow extends StatelessWidget {
  const _MatterRow({
    required this.initials,
    required this.name,
    required this.type,
    required this.status,
    required this.tint,
  });
  final String initials, name, type, status;
  final Color tint;
  @override
  Widget build(BuildContext context) => Padding(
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
                style: const TextStyle(color: Color(0xFF87938B), fontSize: 10),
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
  );
}

class _AgendaRow extends StatelessWidget {
  const _AgendaRow({
    required this.time,
    required this.title,
    required this.detail,
    required this.color,
  });
  final String time, title, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 41,
          child: Text(
            time,
            style: const TextStyle(
              color: Color(0xFF7F8C83),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(width: 2, height: 35, color: color.withAlpha(90)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: const TextStyle(color: Color(0xFF87938B), fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MattersPage extends StatelessWidget {
  const MattersPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Matters',
    subtitle: 'Manage your cases, documents and important dates.',
    action: FilledButton.icon(
      onPressed: () => showCreateDialog(context, 'matter'),
      icon: const Icon(Icons.add, size: 17),
      label: const Text('New matter'),
      style: FilledButton.styleFrom(
        backgroundColor: forest,
        foregroundColor: Colors.white,
      ),
    ),
    child: _SectionCard(
      title: 'All matters  ·  3',
      child: Column(
        children: const [
          _MatterRow(
            initials: 'RS',
            name: 'Sharma v. State of Maharashtra',
            type: 'CR/2025/0142 · Bombay High Court',
            status: 'Active',
            tint: Color(0xFFE9F1EB),
          ),
          Divider(height: 1),
          _MatterRow(
            initials: 'MI',
            name: 'Mehta Industries v. Rao',
            type: 'COM/2024/0088 · City Civil Court',
            status: 'In progress',
            tint: Color(0xFFF4ECE1),
          ),
          Divider(height: 1),
          _MatterRow(
            initials: 'AK',
            name: 'Khan v. Municipal Corporation',
            type: 'CIV/2025/0306 · District Court, Pune',
            status: 'Active',
            tint: Color(0xFFE9EDF4),
          ),
        ],
      ),
    ),
  );
}

class ClientsPage extends StatelessWidget {
  const ClientsPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Clients',
    subtitle: 'Keep client details and matter relationships organized.',
    action: FilledButton.icon(
      onPressed: () => showCreateDialog(context, 'client'),
      icon: const Icon(Icons.person_add_alt_1, size: 17),
      label: const Text('Add client'),
      style: FilledButton.styleFrom(
        backgroundColor: forest,
        foregroundColor: Colors.white,
      ),
    ),
    child: _SectionCard(
      title: 'Your clients  ·  3',
      child: Column(
        children: const [
          _ClientRow(
            name: 'Rohan Sharma',
            detail: '2 active matters · Mumbai',
            initials: 'RS',
          ),
          Divider(height: 1),
          _ClientRow(
            name: 'Mehta Industries Pvt. Ltd.',
            detail: '1 active matter · Mumbai',
            initials: 'MI',
          ),
          Divider(height: 1),
          _ClientRow(
            name: 'Ayesha Khan',
            detail: '1 active matter · Pune',
            initials: 'AK',
          ),
        ],
      ),
    ),
  );
}

class _ClientRow extends StatelessWidget {
  const _ClientRow({
    required this.name,
    required this.detail,
    required this.initials,
  });
  final String name, detail, initials;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: CircleAvatar(
      backgroundColor: const Color(0xFFEAF2EC),
      child: Text(
        initials,
        style: const TextStyle(
          color: forest,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    ),
    title: Text(
      name,
      style: const TextStyle(
        color: ink,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
    subtitle: Text(detail, style: const TextStyle(fontSize: 11)),
    trailing: const Icon(
      Icons.chevron_right,
      color: Color(0xFF9AA49D),
      size: 19,
    ),
  );
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Calendar',
    subtitle: 'Hearings and appointments in one view.',
    action: OutlinedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.calendar_today_outlined, size: 15),
      label: const Text('December 2026'),
    ),
    child: _SectionCard(
      title: 'Upcoming',
      child: Column(
        children: const [
          _HearingRow(
            day: '27',
            month: 'DEC',
            title: 'Sharma v. State of Maharashtra',
            court: 'Bombay High Court · Court 12',
            time: '10:30 AM',
          ),
          Divider(height: 1),
          _HearingRow(
            day: '29',
            month: 'DEC',
            title: 'Mehta Industries v. Rao',
            court: 'City Civil Court, Mumbai',
            time: '11:00 AM',
          ),
          Divider(height: 1),
          _HearingRow(
            day: '30',
            month: 'DEC',
            title: 'Khan v. Municipal Corporation',
            court: 'District Court, Pune',
            time: '2:15 PM',
          ),
        ],
      ),
    ),
  );
}

class AiPage extends StatelessWidget {
  const AiPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'AI workspace',
    subtitle: 'Work with your matter context and documents.',
    child: Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 440),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EDE9)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2EC),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.auto_awesome, color: forest),
          ),
          const SizedBox(height: 16),
          const Text(
            'What are you working on?',
            style: TextStyle(
              color: ink,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Choose a matter to ground your work in its documents and history.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF78857C), fontSize: 12),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: TextField(
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Ask a question or describe a task…',
                alignLabelWithHint: true,
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.arrow_upward_rounded, color: forest),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children:
                [
                      'Summarize a case',
                      'Prepare for a hearing',
                      'Review a document',
                    ]
                    .map(
                      (s) => ActionChip(
                        label: Text(s, style: const TextStyle(fontSize: 11)),
                        onPressed: () {},
                      ),
                    )
                    .toList(),
          ),
        ],
      ),
    ),
  );
}

Future<void> showCreateDialog(BuildContext context, String kind) async {
  final name = TextEditingController();
  final second = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(kind == 'matter' ? 'Create a matter' : 'Add a client'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: kind == 'matter' ? 'Matter title' : 'Client name',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: second,
              decoration: InputDecoration(
                labelText: kind == 'matter'
                    ? 'Court / case number'
                    : 'Email or phone',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (name.text.trim().isEmpty) return;
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${kind == 'matter' ? 'Matter' : 'Client'} details captured for setup. Connect the API to save records.',
                ),
              ),
            );
          },
          child: const Text('Continue'),
        ),
      ],
    ),
  );
}
