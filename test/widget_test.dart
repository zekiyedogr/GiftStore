import 'package:flutter_test/flutter_test.dart';
import 'package:gift_store/main.dart';

void main() {
  testWidgets('The Gift Store app is opening...', (WidgetTester tester) async {
    await tester.pumpWidget(const GiftStoreApp());

    expect(find.text('Discover'), findsOneWidget);
  });
}