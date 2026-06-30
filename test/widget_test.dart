import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loyalty_app/main.dart';

void main() {
  testWidgets('shows the auth splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: LoyaltyPlusApp()));

    expect(find.text('LoyaltyPlus'), findsOneWidget);
    expect(find.text('Treasures await in every transaction.'), findsOneWidget);
  });
}
