import 'package:alpha_core/alpha_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'extras_test.dart' show signedInBackend;
import 'helpers.dart';

void main() {
  testWidgets('the shop account shows at once, without waiting for the shop', (
    tester,
  ) async {
    final backend = await signedInBackend(tester);
    late String id;
    await tester.runAsync(() async {
      await backend.catalog.saveSettings(
        AppSettings.fromMap({
          ...SeedData.settings.toMap(),
          'loginMode': 'sms',
          'jazzCashAccount': '0300 1234567',
        }),
      );
      id = await backend.orders.place(
        LpgOrder(
          customerId: backend.auth.uid!,
          customerName: 'Sara',
          customerPhone: '+923001234567',
          items: const [
            OrderItem(
              productId: 'cyl-11-8kg',
              name: '11.8kg Gas Cylinder',
              sizeKg: 11.8,
              type: PurchaseType.refill,
              unitPrice: 3296,
              quantity: 1,
            ),
          ],
          subtotal: 3296,
          deliveryFee: 150,
          total: 3446,
          address: const Address(
            label: 'Home',
            line1: 'House 12',
            area: 'Gulberg',
          ),
          paymentMethod: PaymentMethod.jazzCash,
        ),
      );
    });
    await pumpApp(tester, backend);
    await tapText(tester, 'My orders');
    // Not "payment details coming": the customer can pay right now.
    expect(find.text('Pay Rs. 3,446'), findsOneWidget);
    expect(find.text('Payment details coming'), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/orders/$id/payment');
    await tester.pumpAndSettle();
    expect(find.textContaining('0300 1234567'), findsWidgets);
  });
}
