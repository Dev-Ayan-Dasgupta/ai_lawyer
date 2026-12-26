import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_page.dart';
import 'data/api_client.dart';

void main() => runApp(const ProviderScope(child: CounselApp()));

const ink = Color(0xFF17251F);
const forest = Color(0xFF205B45);
const canvas = Color(0xFFF7F8F5);

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider).session != null;
      final authLocation =
          state.uri.path == '/login' || state.uri.path == '/register';
      if (!signedIn && !authLocation) return '/login';
      if (signedIn && authLocation) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const AuthPage(register: false),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const AuthPage(register: true),
      ),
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

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.location});
  final String location;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).session;
    final initials = (user?.name ?? 'U')
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Container(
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
          ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 3),
            leading: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFE3EEE5),
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: 11,
                  color: forest,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              user?.name ?? 'Your account',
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
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.compact});
  final bool compact;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).session;
    final initials = (user?.name ?? 'U')
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Container(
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
          CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFFE3EEE5),
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 10,
                color: forest,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              ref.read(sessionProvider.notifier).signOut();
              context.go('/login');
            },
            tooltip: 'Sign out',
            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFF68766E),
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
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
                  _SectionCard(
                    title: 'Upcoming hearings',
                    trailing: TextButton(
                      onPressed: () => context.go('/calendar'),
                      child: const Text('View calendar'),
                    ),
                    child: const _EmptyRecords(
                      icon: Icons.event_available_outlined,
                      title: 'No hearing dates yet',
                      detail:
                          'Calendar and hearing tracking will be added next.',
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
                    child: const _EmptyRecords(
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

class _MatterTable extends ConsumerWidget {
  const _MatterTable();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matters = ref.watch(mattersProvider);
    final clients = ref.watch(clientsProvider);
    return matters.when(
      loading: () => const _LoadingRecords(),
      error: (error, _) => _RecordError(message: apiErrorMessage(error)),
      data: (records) {
        if (records.isEmpty) {
          return const _EmptyRecords(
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
                initials: _initials(clientNames[recent[index].clientId] ?? 'M'),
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

class MattersPage extends ConsumerWidget {
  const MattersPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matters = ref.watch(mattersProvider);
    final clients = ref.watch(clientsProvider);
    return PageFrame(
      title: 'Matters',
      subtitle: 'Manage your cases, documents and important dates.',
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
      child: _SectionCard(
        title: matters.hasValue
            ? 'All matters  ·  ${matters.value!.length}'
            : 'All matters',
        child: matters.when(
          loading: () => const _LoadingRecords(),
          error: (error, _) => _RecordError(message: apiErrorMessage(error)),
          data: (records) {
            if (records.isEmpty) {
              return const _EmptyRecords(
                icon: Icons.folder_open_outlined,
                title: 'No matters yet',
                detail: 'Create a matter and link it to one of your clients.',
              );
            }
            final clientNames = {
              for (final client in clients.valueOrNull ?? <ClientRecord>[])
                client.id: client.name,
            };
            return Column(
              children: [
                for (var index = 0; index < records.length; index++) ...[
                  if (index > 0) const Divider(height: 1),
                  _MatterRow(
                    initials: _initials(
                      clientNames[records[index].clientId] ?? 'M',
                    ),
                    name: records[index].title,
                    type: [
                      if (records[index].caseNumber?.isNotEmpty == true)
                        records[index].caseNumber,
                      if (records[index].court?.isNotEmpty == true)
                        records[index].court,
                      if (clientNames[records[index].clientId] != null)
                        clientNames[records[index].clientId],
                    ].join(' · '),
                    status: records[index].status,
                    tint: const Color(0xFFE9F1EB),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class ClientsPage extends ConsumerWidget {
  const ClientsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientsProvider);
    return PageFrame(
      title: 'Clients',
      subtitle: 'Keep client details and matter relationships organized.',
      action: FilledButton.icon(
        onPressed: () => showClientDialog(context, ref),
        icon: const Icon(Icons.person_add_alt_1, size: 17),
        label: const Text('Add client'),
        style: FilledButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
        ),
      ),
      child: _SectionCard(
        title: clients.hasValue
            ? 'Your clients  ·  ${clients.value!.length}'
            : 'Your clients',
        child: clients.when(
          loading: () => const _LoadingRecords(),
          error: (error, _) => _RecordError(message: apiErrorMessage(error)),
          data: (records) => records.isEmpty
              ? const _EmptyRecords(
                  icon: Icons.people_outline,
                  title: 'No clients yet',
                  detail: 'Add your first client to start organizing matters.',
                )
              : Column(
                  children: [
                    for (var index = 0; index < records.length; index++) ...[
                      if (index > 0) const Divider(height: 1),
                      _ClientRow(
                        name: records[index].name,
                        detail:
                            [
                              if (records[index].email?.isNotEmpty == true)
                                records[index].email,
                              if (records[index].phone?.isNotEmpty == true)
                                records[index].phone,
                            ].join(' · ').isEmpty
                            ? 'Client'
                            : [
                                if (records[index].email?.isNotEmpty == true)
                                  records[index].email,
                                if (records[index].phone?.isNotEmpty == true)
                                  records[index].phone,
                              ].join(' · '),
                        initials: _initials(records[index].name),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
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
    child: const _SectionCard(
      title: 'Upcoming',
      child: _EmptyRecords(
        icon: Icons.event_available_outlined,
        title: 'No hearing dates yet',
        detail:
            'Hearing and calendar management is the next product milestone.',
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

String _initials(String value) => value
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0].toUpperCase())
    .join();

class _LoadingRecords extends StatelessWidget {
  const _LoadingRecords();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(28),
    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );
}

class _RecordError extends StatelessWidget {
  const _RecordError({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Text(message, style: const TextStyle(color: Color(0xFFB4473D))),
  );
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
    child: Column(
      children: [
        Icon(icon, color: forest, size: 24),
        const SizedBox(height: 9),
        Text(
          title,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(detail, textAlign: TextAlign.center),
      ],
    ),
  );
}

Future<void> showClientDialog(BuildContext context, WidgetRef? ref) async {
  if (ref == null) return;
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  String? error;
  var busy = false;
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Add a client'),
        content: SizedBox(
          width: 390,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Client name *'),
              ),
              const SizedBox(height: 11),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (optional)',
                ),
              ),
              const SizedBox(height: 11),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone (optional)',
                ),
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
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    if (name.text.trim().length < 2) {
                      setDialogState(() => error = 'Enter the client name.');
                      return;
                    }
                    setDialogState(() {
                      busy = true;
                      error = null;
                    });
                    try {
                      await ref
                          .read(apiClientProvider)
                          .createClient(
                            name: name.text,
                            email: email.text,
                            phone: phone.text,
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
                : const Text('Save client'),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  email.dispose();
  phone.dispose();
  if (saved == true && context.mounted) {
    ref.invalidate(clientsProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Client added.')));
  }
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
