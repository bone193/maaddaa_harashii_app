import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/main.dart';

void main() {
  testWidgets('App smoke test - verifies MAADDAA HARAASHII loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MaaddaaHarashiiApp());
    await tester.pump();
    expect(find.byType(MaaddaaHarashiiApp), findsOneWidget);
  });
}
