import 'package:flutter_test/flutter_test.dart';
import 'package:farmer_app/app/app.dart';

void main() {
  testWidgets('App builds successfully', (tester) async {
    await tester.pumpWidget(const App());

    expect(find.byType(App), findsOneWidget);
  });
}