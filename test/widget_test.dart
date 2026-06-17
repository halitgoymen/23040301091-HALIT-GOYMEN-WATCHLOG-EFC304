import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/main.dart';

void main() {
  testWidgets('WatchLog smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WatchLogApp());
    expect(find.byType(WatchLogApp), findsOneWidget);
  });
}
