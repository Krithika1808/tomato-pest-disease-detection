import 'package:flutter_test/flutter_test.dart';

import 'package:tomato_guard/main.dart';

void main() {
  testWidgets('App launches with login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PlantGuardApp());

    // Verify the login screen is displayed
    expect(find.text('PlantGuard'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
