import 'package:flutter/material.dart';

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
    this.headerBottomSpacing = 25,
  });
  final String title, subtitle;
  final Widget child;
  final Widget? action;
  final double headerBottomSpacing;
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
                SizedBox(height: headerBottomSpacing),
                child,
              ],
            ),
          ),
        ),
      );
    },
  );
}
