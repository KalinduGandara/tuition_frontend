import 'package:flutter_test/flutter_test.dart';

import 'package:tuition_app/app.dart';

void main() {
  testWidgets('App boots to the login screen', (tester) async {
    await tester.pumpWidget(const TuitionApp(apiBaseUrl: 'https://example.test'));
    await tester.pump();

    expect(find.text('Tuition Management'), findsWidgets);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
