import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/api_client.dart';

Future<void> showClientDialog(BuildContext context, WidgetRef ref) async {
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
