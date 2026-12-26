import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../data/api_client.dart';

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
