import 'package:flutter_test/flutter_test.dart';
import 'package:matchinetest/main.dart';

void main() {
  testWidgets('renders the trading overview', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Market overview'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('Watchlists'), findsOneWidget);
    expect(find.text('Holdings'), findsOneWidget);
  });
}
