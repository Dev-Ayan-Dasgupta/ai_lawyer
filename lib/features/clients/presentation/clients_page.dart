import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/client_row.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/record_widgets.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/api_client.dart';
import 'client_dialog.dart';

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
      child: SectionCard(
        title: clients.hasValue
            ? 'Your clients  ·  ${clients.value!.length}'
            : 'Your clients',
        child: clients.when(
          loading: () => const LoadingRecords(),
          error: (error, _) => RecordError(message: apiErrorMessage(error)),
          data: (records) => records.isEmpty
              ? const EmptyRecords(
                  icon: Icons.people_outline,
                  title: 'No clients yet',
                  detail: 'Add your first client to start organizing matters.',
                )
              : Column(
                  children: [
                    for (var index = 0; index < records.length; index++) ...[
                      if (index > 0) const Divider(height: 1),
                      ClientRow(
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
                        initials: initialsFor(records[index].name),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
