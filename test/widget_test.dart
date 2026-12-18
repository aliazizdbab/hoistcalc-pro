import 'package:flutter_test/flutter_test.dart';
import 'package:hoistcalc_pro/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HoistCalcApp renders default calculation and toggles Arabic RTL',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HoistCalcApp());
    await tester.pumpAndSettle();

    // Default sample: 8 ft bare drum, 1.5 in wire, 10 lines, Lebus -> 0.839 ft
    expect(find.text('HoistCalc Pro'), findsOneWidget);
    expect(find.text('0.839'), findsOneWidget);

    // Toggle to Arabic (RTL)
    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();

    expect(find.text('حاسبة ونش الحفر والترفل'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
  });
}
