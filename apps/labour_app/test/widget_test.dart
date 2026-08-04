import 'package:flutter_test/flutter_test.dart';
import 'package:labour_app/app/app.dart';

void main() {
  testWidgets('Labour App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const LabourApp());

    expect(find.byType(LabourApp), findsOneWidget);
  });
}