import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrap_drawer/app/app_shell.dart';
import 'package:scrap_drawer/data/local_scrap_repository.dart';
import 'package:scrap_drawer/state/scrap_store.dart';

void main() {
  testWidgets('starts with the review-focused landing screen', (tester) async {
    final store = ScrapStore(LocalScrapRepository());
    await tester.pumpWidget(MaterialApp(home: AppShell(store: store)));
    expect(find.text('Start clearing photos'), findsOneWidget);
  });
}
