import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrap_drawer/app/app_shell.dart';
import 'package:scrap_drawer/data/local_scrap_repository.dart';
import 'package:scrap_drawer/state/scrap_store.dart';

void main() {
  testWidgets('navigation moves from home to drawers', (tester) async {
    final store = ScrapStore(LocalScrapRepository());
    await tester.pumpWidget(MaterialApp(home: AppShell(store: store)));
    expect(find.text('Your little drawer'), findsOneWidget);

    await tester.tap(find.text('Drawers'));
    await tester.pumpAndSettle();

    expect(find.text('Sort your little things'), findsOneWidget);
  });
}
