import 'package:flutter_test/flutter_test.dart';
import 'package:farmer_app/app/app.dart';

void main() {
  testWidgets('App builds successfully', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(App), findsOneWidget);
  });
}