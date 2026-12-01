import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:med_tech/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MedTechApp());
    expect(find.byType(MedTechApp), findsOneWidget);
    // Let splash finish and transition to onboarding
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MedTechApp), findsOneWidget);
  });
}
