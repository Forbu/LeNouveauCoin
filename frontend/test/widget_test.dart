import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lenouveaucoin/app/app.dart';

void main() {
  testWidgets('App boots and shows the LeNouveauCoin brand', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LeNouveauCoinApp()));
    await tester.pump();
    // The new top-nav uses 'LeNouveauCoin' as the wordmark.
    expect(find.text('LeNouveauCoin'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
  });
}
