import '../dates.dart';
import 'address.dart';
import 'order_status.dart';
import 'payment_request.dart';
import 'product.dart';

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.sizeKg,
    required this.type,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String name;
  final double sizeKg;
  final PurchaseType type;
  final int unitPrice;
  final int quantity;

  int get lineTotal => unitPrice * quantity;

  /// A stove, regulator or other non-gas item (sold at one price, no empty
  /// cylinder to swap). Accessories are recorded with size 0.
  bool get isAccessory => sizeKg <= 0;

  /// "Refill" / "New cylinder" / "Accessory".
  String get typeLabel => isAccessory ? 'Accessory' : type.label;

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    productId: m['productId'] as String? ?? '',
    name: m['name'] as String? ?? '',
    sizeKg: (m['sizeKg'] as num?)?.toDouble() ?? 0,
    type: PurchaseType.parse(m['type'] as String?),
    unitPrice: (m['unitPrice'] as num?)?.round() ?? 0,
    quantity: (m['quantity'] as num?)?.toInt() ?? 1,
  );

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name': name,
    'sizeKg': sizeKg,
    'type': type.name,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };
}

class StatusEvent {
  const StatusEvent({
    required this.status,
    required this.at,
    this.by = '',
    this.note = '',
  });

  final OrderStatus status;
  final DateTime at;
  final String by; // uid of customer / admin / rider
  final String note;

  factory StatusEvent.fromMap(Map<String, dynamic> m) => StatusEvent(
    status: OrderStatus.parse(m['status'] as String?),
    at: readDate(m['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    by: m['by'] as String? ?? '',
    note: m['note'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'status': status.name,
    'at': at,
    'by': by,
    'note': note,
  };
}

/// An order document in `orders/{id}`. Shared by all three apps.
class LpgOrder {
  const LpgOrder({
    this.id = '',
    this.orderNumber = '',
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerType = CustomerSegment.home,
    this.businessName = '',
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.address,
    this.paymentMethod = PaymentMethod.cashOnDelivery,
    this.paymentStatus = PaymentStatus.pending,
    this.paymentReference = '',
    this.status = OrderStatus.placed,
    this.history = const [],
    this.scheduledFor,
    this.notes = '',
    this.riderId,
    this.riderName,
    this.riderPhone,
    this.cancelReason = '',
    this.rating,
    this.feedback = '',
    this.cashCollected,
    this.arrivedAt,
    this.emptiesCollected,
    this.paymentRequest,
    this.receiptAt,
    this.paidAmount,
    this.paymentIssue = '',
    this.couponCode = '',
    this.couponDiscount = 0,
    this.pointsUsed = 0,
    this.pointsDiscount = 0,
    this.rewardedAt,
    this.pointsSettledAt,
    this.pointsRefundedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final CustomerSegment customerType;
  final String businessName;
  final List<OrderItem> items;
  final int subtotal;
  final int deliveryFee;
  final int total;
  final Address address;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;

  /// Transaction ID for JazzCash / Easypaisa / bank transfers.
  final String paymentReference;
  final OrderStatus status;
  final List<StatusEvent> history;

  /// Null means "deliver as soon as possible".
  final DateTime? scheduledFor;
  final String notes;
  final String? riderId;
  final String? riderName;
  final String? riderPhone;
  final String cancelReason;

  /// 1–5 stars left by the customer after delivery.
  final int? rating;
  final String feedback;

  /// Cash the rider took at the door (set when delivered).
  final int? cashCollected;

  /// When the rider tapped "I've arrived" at the door.
  final DateTime? arrivedAt;

  /// Empty cylinders the rider took back.
  final int? emptiesCollected;

  /// Payment instructions the shop sent to the customer's screen.
  final PaymentRequest? paymentRequest;

  /// When the customer last uploaded a payment receipt.
  final DateTime? receiptAt;

  /// Rupees the customer says they sent (checked by the shop).
  final int? paidAmount;

  /// What is wrong with the payment or receipt, said by the shop
  /// ("The receipt is not clear"). Empty when fine.
  final String paymentIssue;

  /// Discount code used (a friend's "REF-…" code counts too) and what it took off.
  final String couponCode;
  final int couponDiscount;

  /// Reward points spent, and the rupees they took off.
  final int pointsUsed;
  final int pointsDiscount;

  /// Filled in by the shop's app: points were given for this delivery, the
  /// spent points were taken from the balance, or given back after a cancel.
  final DateTime? rewardedAt;
  final DateTime? pointsSettledAt;
  final DateTime? pointsRefundedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get discount => couponDiscount + pointsDiscount;

  // ---- Scheduled delivery ------------------------------------------------------

  /// How long before a scheduled window starts the order becomes a normal job
  /// (riders see it, the shop starts looking for someone).
  static const scheduleLead = Duration(hours: 2);

  bool get isScheduled => scheduledFor != null;

  /// "Afternoon 12pm–4pm": the time window the customer picked.
  String get slotText {
    final first = notes.split('\n').first;
    return first.startsWith('Slot: ') ? first.substring(6).trim() : '';
  }

  /// The customer's own notes, without the automatic "Slot: …" line.
  String get customerNotes =>
      notes.split('\n').where((l) => !l.startsWith('Slot: ')).join('\n').trim();

  /// Scheduled, still open, and the window is further away than [scheduleLead]:
  /// nobody needs to act on delivery yet.
  bool isUpcoming([DateTime? now]) =>
      scheduledFor != null &&
      (status == OrderStatus.placed ||
          status == OrderStatus.confirmed ||
          status == OrderStatus.assigned) &&
      scheduledFor!.isAfter((now ?? DateTime.now()).add(scheduleLead));

  bool get canBeRated => status == OrderStatus.delivered && rating == null;

  int get cylinderCount =>
      items.where((i) => !i.isAccessory).fold(0, (n, i) => n + i.quantity);

  /// "2 cylinders", "1 cylinder + 1 accessory", "1 accessory".
  String get itemsCountLabel {
    final c = cylinderCount, a = accessoryCount;
    String n(int v, String w) => '$v $w${v == 1 ? '' : 's'}';
    if (a == 0) return n(c, 'cylinder');
    if (c == 0)
      return n(a, 'accessory').replaceAll('accessorys', 'accessories');
    return '${n(c, 'cylinder')} + ${n(a, 'accessory').replaceAll('accessorys', 'accessories')}';
  }

  /// Stoves, regulators and other accessories in the order.
  int get accessoryCount =>
      items.where((i) => i.isAccessory).fold(0, (n, i) => n + i.quantity);

  /// Empties the rider should collect (one per refill cylinder).
  int get emptiesToCollect => items
      .where((i) => i.type == PurchaseType.refill && !i.isAccessory)
      .fold(0, (n, i) => n + i.quantity);

  String get displayNumber => orderNumber.isNotEmpty
      ? orderNumber
      : '#${id.substring(0, 6).toUpperCase()}';

  DateTime? timeOf(OrderStatus s) {
    for (final e in history.reversed) {
      if (e.status == s) return e.at;
    }
    return null;
  }

  factory LpgOrder.fromMap(String id, Map<String, dynamic> m) => LpgOrder(
    id: id,
    orderNumber: m['orderNumber'] as String? ?? '',
    customerId: m['customerId'] as String? ?? '',
    customerName: m['customerName'] as String? ?? '',
    customerPhone: m['customerPhone'] as String? ?? '',
    customerType: CustomerSegment.parse(m['customerType'] as String?),
    businessName: m['businessName'] as String? ?? '',
    items: [
      for (final i in (m['items'] as List? ?? const []))
        OrderItem.fromMap(Map<String, dynamic>.from(i as Map)),
    ],
    subtotal: (m['subtotal'] as num?)?.round() ?? 0,
    deliveryFee: (m['deliveryFee'] as num?)?.round() ?? 0,
    total: (m['total'] as num?)?.round() ?? 0,
    address: Address.fromMap(
      '',
      Map<String, dynamic>.from(m['address'] as Map? ?? const {}),
    ),
    paymentMethod: PaymentMethod.parse(m['paymentMethod'] as String?),
    paymentStatus: PaymentStatus.parse(m['paymentStatus'] as String?),
    paymentReference: m['paymentReference'] as String? ?? '',
    status: OrderStatus.parse(m['status'] as String?),
    history: [
      for (final e in (m['history'] as List? ?? const []))
        StatusEvent.fromMap(Map<String, dynamic>.from(e as Map)),
    ],
    scheduledFor: readDate(m['scheduledFor']),
    notes: m['notes'] as String? ?? '',
    riderId: m['riderId'] as String?,
    riderName: m['riderName'] as String?,
    riderPhone: m['riderPhone'] as String?,
    cancelReason: m['cancelReason'] as String? ?? '',
    rating: (m['rating'] as num?)?.toInt(),
    feedback: m['feedback'] as String? ?? '',
    cashCollected: (m['cashCollected'] as num?)?.round(),
    paymentRequest: m['paymentRequest'] is Map
        ? PaymentRequest.fromMap(
            Map<String, dynamic>.from(m['paymentRequest'] as Map),
          )
        : null,
    receiptAt: readDate(m['receiptAt']),
    paidAmount: (m['paidAmount'] as num?)?.round(),
    paymentIssue: m['paymentIssue'] as String? ?? '',
    couponCode: m['couponCode'] as String? ?? '',
    couponDiscount: (m['couponDiscount'] as num?)?.round() ?? 0,
    pointsUsed: (m['pointsUsed'] as num?)?.toInt() ?? 0,
    pointsDiscount: (m['pointsDiscount'] as num?)?.round() ?? 0,
    rewardedAt: readDate(m['rewardedAt']),
    pointsSettledAt: readDate(m['pointsSettledAt']),
    pointsRefundedAt: readDate(m['pointsRefundedAt']),
    arrivedAt: readDate(m['arrivedAt']),
    emptiesCollected: (m['emptiesCollected'] as num?)?.toInt(),
    createdAt: readDate(m['createdAt']),
    updatedAt: readDate(m['updatedAt']),
  );

  /// The same order with payment instructions attached (used to show the
  /// shop's default account before the shop sends its own).
  LpgOrder withPaymentRequest(PaymentRequest? request) => LpgOrder(
    id: id,
    orderNumber: orderNumber,
    customerId: customerId,
    customerName: customerName,
    customerPhone: customerPhone,
    customerType: customerType,
    businessName: businessName,
    items: items,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    total: total,
    address: address,
    paymentMethod: paymentMethod,
    paymentStatus: paymentStatus,
    paymentReference: paymentReference,
    status: status,
    history: history,
    scheduledFor: scheduledFor,
    notes: notes,
    riderId: riderId,
    riderName: riderName,
    riderPhone: riderPhone,
    cancelReason: cancelReason,
    rating: rating,
    feedback: feedback,
    cashCollected: cashCollected,
    arrivedAt: arrivedAt,
    emptiesCollected: emptiesCollected,
    paymentRequest: request,
    receiptAt: receiptAt,
    paidAmount: paidAmount,
    paymentIssue: paymentIssue,
    couponCode: couponCode,
    couponDiscount: couponDiscount,
    pointsUsed: pointsUsed,
    pointsDiscount: pointsDiscount,
    rewardedAt: rewardedAt,
    pointsSettledAt: pointsSettledAt,
    pointsRefundedAt: pointsRefundedAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'orderNumber': orderNumber,
    'customerId': customerId,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'customerType': customerType.name,
    'businessName': businessName,
    'items': [for (final i in items) i.toMap()],
    'subtotal': subtotal,
    'deliveryFee': deliveryFee,
    'total': total,
    'address': address.toMap(),
    'paymentMethod': paymentMethod.name,
    'paymentStatus': paymentStatus.name,
    'paymentReference': paymentReference,
    'status': status.name,
    'history': [for (final e in history) e.toMap()],
    'scheduledFor': scheduledFor,
    'notes': notes,
    'riderId': riderId,
    'riderName': riderName,
    'riderPhone': riderPhone,
    'cancelReason': cancelReason,
    'rating': rating,
    'feedback': feedback,
    'cashCollected': cashCollected,
    // Only present when a discount was used.
    if (couponDiscount + pointsDiscount > 0) ...{
      'couponCode': couponCode,
      'couponDiscount': couponDiscount,
      'pointsUsed': pointsUsed,
      'pointsDiscount': pointsDiscount,
      'discount': couponDiscount + pointsDiscount,
    },
    // Only written later by the shop / customer, never when an order is created.
    if (paymentRequest != null) 'paymentRequest': paymentRequest!.toMap(),
    if (receiptAt != null) 'receiptAt': receiptAt,
    if (paidAmount != null) 'paidAmount': paidAmount,
    if (paymentIssue.isNotEmpty) 'paymentIssue': paymentIssue,
    // Only written once the rider arrives (never when an order is created).
    if (arrivedAt != null) 'arrivedAt': arrivedAt,
    'emptiesCollected': emptiesCollected,
    'cylinderCount': cylinderCount,
    'emptiesToCollect': emptiesToCollect,
  };
}
