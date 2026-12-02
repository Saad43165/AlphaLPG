import 'package:alpha_core/alpha_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'extras_test.dart' show signedInBackend;
import 'helpers.dart';

LpgOrder _order(String uid) => LpgOrder(
  customerId: uid,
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
  deliveryFee: 0,
  total: 3296,
  address: const Address(label: 'Home', line1: 'House 12', area: 'Gulberg'),
);

void main() {
  testWidgets('the order report fills in and changes by itself', (
    tester,
  ) async {
    final backend = await signedInBackend(tester);
    final uid = backend.auth.uid!;
    await tester.runAsync(() async {
      final id = await backend.orders.place(_order(uid));
      await backend.orders.updateStatus(id, OrderStatus.delivered, 'admin');
    });
    await pumpApp(tester, backend);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/report');
    await tester.pumpAndSettle();
    expect(find.text('My order report'), findsOneWidget);
    expect(find.text('Rs. 3,296'), findsWidgets);
    expect(find.text('1'), findsWidgets);

    // Another delivery arrives while the report is open: it updates.
    await tester.runAsync(() async {
      final id = await backend.orders.place(_order(uid));
      await backend.orders.updateStatus(id, OrderStatus.delivered, 'admin');
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pumpAndSettle();
    expect(find.text('Rs. 6,592'), findsWidgets);
    expect(find.text('Share my report'), findsOneWidget);

    // Sharing opens a finished report card (a picture), not plain text.
    await tester.ensureVisible(find.text('Share my report'));
    await tester.tap(find.text('Share my report'));
    await tester.pumpAndSettle();
    expect(find.text('Share report'), findsOneWidget);
    expect(find.text('Orders delivered'), findsWidgets);
  });
}
