import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:counsel_os/main.dart';

void main() {
  testWidgets('dashboard shell renders the practice overview', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: CounselApp()));
    await tester.pumpAndSettle();

    expect(find.text('CounselOS'), findsOneWidget);
    expect(find.text('Upcoming hearings'), findsWidgets);
    expect(find.text('Active matters'), findsOneWidget);
  });

  testWidgets('dashboard adapts to a mobile viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: CounselApp()));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Aarav'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
