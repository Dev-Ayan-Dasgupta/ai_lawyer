import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ClientRow extends StatelessWidget {
  const ClientRow({
    super.key,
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
