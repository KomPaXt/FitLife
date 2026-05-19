import 'package:flutter_test/flutter_test.dart';
import 'package:fitlife_app/main.dart';

void main() {
  testWidgets('FitLife app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const FitLifeApp());

    expect(find.text('Welcome to FitLife 💪'), findsOneWidget);
  });
}