import 'package:alpha_core/alpha_core.dart';

import '../widgets/payment.dart';

/// Until the shop sends its own payment instructions, an unpaid online order
/// shows the shop's saved account for that method, so the customer can pay at
/// once instead of waiting.
extension DefaultShopAccount on LpgOrder {
  LpgOrder withShopAccount(AppSettings settings) {
    if (paymentRequest != null ||
        !paymentMethod.isPrepaid ||
        paymentStatus == PaymentStatus.paid ||
        status == OrderStatus.cancelled) {
      return this;
    }
    final account = paymentMethod.accountIn(settings).trim();
    if (account.isEmpty) return this;
    return withPaymentRequest(
      PaymentRequest(method: paymentMethod, account: account, amount: total),
    );
  }
}
