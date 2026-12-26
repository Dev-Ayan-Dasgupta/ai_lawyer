import 'package:flutter/material.dart';

import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/record_widgets.dart';
import '../../../core/widgets/section_card.dart';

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
    child: const SectionCard(
      title: 'Upcoming',
      child: EmptyRecords(
        icon: Icons.event_available_outlined,
        title: 'No hearing dates yet',
        detail:
            'Hearing and calendar management is the next product milestone.',
      ),
    ),
  );
}
