import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class LoadingRecords extends StatelessWidget {
  const LoadingRecords({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(28),
    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );
}

class RecordError extends StatelessWidget {
  const RecordError({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Text(message, style: const TextStyle(color: Color(0xFFB4473D))),
  );
}

class EmptyRecords extends StatelessWidget {
  const EmptyRecords({
    super.key,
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

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});
  final String status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEDF4EE),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: const TextStyle(
        color: forest,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
