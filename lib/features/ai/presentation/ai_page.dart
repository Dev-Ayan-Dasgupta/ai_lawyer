import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_frame.dart';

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
