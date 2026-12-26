import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:counsel_os/data/api_client.dart';
import 'package:counsel_os/main.dart';

void main() {
  testWidgets('unauthenticated users see the sign-in page', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: CounselApp()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('firm registration fits a mobile viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: CounselApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your firm workspace'), findsOneWidget);
    expect(find.text('Firm name'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('matter detail shows its client and case information', (
    tester,
  ) async {
    const matter = MatterDetail(
      id: 'matter-1',
      clientId: 'client-1',
      title: 'Sharma v. State',
      status: 'active',
      caseNumber: 'CR/2026/104',
      court: 'Bombay High Court',
      matterType: 'Criminal',
      client: ClientRecord(
        id: 'client-1',
        name: 'Rohan Sharma',
        email: 'rohan@example.com',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matterDetailProvider('matter-1').overrideWith((ref) async => matter),
        ],
        child: const MaterialApp(
          home: Scaffold(body: MatterDetailPage(matterId: 'matter-1')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sharma v. State'), findsOneWidget);
    expect(find.text('Rohan Sharma'), findsOneWidget);
    expect(find.text('Bombay High Court'), findsOneWidget);
    expect(find.text('CR/2026/104'), findsWidgets);
    expect(find.text('No matter documents yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('matter list searches and switches between list and cards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mattersProvider.overrideWith(
            (ref) async => const [
              MatterRecord(
                id: 'matter-1',
                clientId: 'client-1',
                title: 'Sharma v State',
                caseNumber: 'CR/77/26',
                court: 'Bombay High Court',
                status: 'active',
              ),
              MatterRecord(
                id: 'matter-2',
                clientId: 'client-2',
                title: 'Mehta v Rao',
                caseNumber: 'COM/12/26',
                court: 'City Civil Court',
                status: 'closed',
              ),
            ],
          ),
          clientsProvider.overrideWith(
            (ref) async => const [
              ClientRecord(id: 'client-1', name: 'Rohan Sharma'),
              ClientRecord(id: 'client-2', name: 'Mehta Industries'),
            ],
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: MattersPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sharma v State'), findsOneWidget);
    expect(find.text('Mehta v Rao'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'CR/77');
    await tester.pumpAndSettle();
    expect(find.text('Sharma v State'), findsOneWidget);
    expect(find.text('Mehta v Rao'), findsNothing);

    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.text('Sharma v State'), findsOneWidget);

    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT HEARING'), findsOneWidget);
    expect(find.text('Not scheduled'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
