import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_vault/main.dart';

void main() {
  testWidgets('App launch test', (WidgetTester tester) async {
    // Yahan humne MyApp ki jagah LifeVaultApp kar diya hai
    await tester.pumpWidget(const ProviderScope(child: LifeVaultApp()));

    // App start hone ka check
    expect(find.text('LifeVault Setup Done!'), findsOneWidget);
  });
}
