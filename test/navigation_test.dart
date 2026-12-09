import 'package:flutter_test/flutter_test.dart';
import 'package:scrap_drawer/app/scrap_drawer_app.dart';

void main() {
  testWidgets('navigation moves between the app sections', (tester) async {
    await tester.pumpWidget(const ScrapDrawerApp());
    expect(find.text('Your little drawer'), findsOneWidget);

    await tester.tap(find.text('Drawers'));
    await tester.pumpAndSettle();
    expect(find.text('Sort your little things'), findsOneWidget);

    await tester.tap(find.text('Add scrap'));
    await tester.pumpAndSettle();
    expect(find.text('Keep a small thing'), findsOneWidget);
  });
}
