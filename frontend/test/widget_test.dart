import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/main.dart';

void main() {
  testWidgets('Login screen shows NODAL and Login', (WidgetTester tester) async {
    await tester.pumpWidget(const NodalApp());

    expect(find.text('NODAL'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
