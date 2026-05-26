import 'package:flutter_test/flutter_test.dart';
import 'package:carenova/app.dart';

void main() {
  testWidgets('CareNova App Splash Screen Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CareNovaApp());

    // Verify that our brand name "CareNova" is rendered on the Splash screen
    expect(find.text('CareNova'), findsOneWidget);
  });
}
