import '../utils/pricing.dart';
import 'address.dart';
import 'product.dart';

enum OrderStatus {
  placed,
  packed,
  outForDelivery,
  delivered,
  cancelled;

  String get label {
    switch (this) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.packed:
        return 'Packed';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  /// The normal progression shown in the tracking timeline.
  static const List<OrderStatus> timeline = <OrderStatus>[
    OrderStatus.placed,
    OrderStatus.packed,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];
}

/// A snapshot of a bought item, so old orders stay correct if the catalog
/// changes.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.variantId,
    required this.title,
    required this.variantLabel,
    required this.unitPrice,
    required this.unitMrp,
    required this.quantity,
  });

  final String productId;
  final String variantId;
  final String title;
  final String variantLabel;
  final int unitPrice;
  final int unitMrp;
  final int quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'productId': productId,
        'variantId': variantId,
        'title': title,
        'variantLabel': variantLabel,
        'unitPrice': unitPrice,
        'unitMrp': unitMrp,
        'quantity': quantity,
      };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
        productId: json['productId'] as String,
        variantId: json['variantId'] as String,
        title: json['title'] as String,
        variantLabel: json['variantLabel'] as String,
        unitPrice: json['unitPrice'] as int,
        unitMrp: json['unitMrp'] as int,
        quantity: json['quantity'] as int,
      );
}

class Order {
  const Order({
    required this.id,
    required this.createdAt,
    required this.lines,
    required this.bill,
    required this.address,
    required this.deliveryType,
    required this.expectedBy,
    required this.payment,
    required this.cashOnDelivery,
    required this.fromCart,
    required this.status,
    required this.statusTimes,
  });

  final String id;
  final DateTime createdAt;
  final List<OrderLine> lines;
  final Bill bill;
  final Address address;
  final DeliveryType deliveryType;
  final DateTime expectedBy;

  /// Display text such as "UPI · name@bank". Never holds a full card number.
  final String payment;
  final bool cashOnDelivery;
  final bool fromCart;
  final OrderStatus status;
  final Map<OrderStatus, DateTime> statusTimes;

  int get total => bill.total;
  int get itemCount =>
      lines.fold(0, (int sum, OrderLine line) => sum + line.quantity);

  bool get canCancel =>
      status != OrderStatus.delivered && status != OrderStatus.cancelled;
  bool get canAdvance => canCancel;

  int get coinsEarnable => bill.coinsEarnable;

  String get itemsSummary {
    final String first = lines.first.title;
    return lines.length == 1 ? first : '$first + ${lines.length - 1} more';
  }

  Order withStatus(OrderStatus next, DateTime at) => Order(
        id: id,
        createdAt: createdAt,
        lines: lines,
        bill: bill,
        address: address,
        deliveryType: deliveryType,
        expectedBy: expectedBy,
        payment: payment,
        cashOnDelivery: cashOnDelivery,
        fromCart: fromCart,
        status: next,
        statusTimes: <OrderStatus, DateTime>{...statusTimes, next: at},
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'lines': lines.map((OrderLine l) => l.toJson()).toList(),
        'bill': bill.toJson(),
        'address': address.toJson(),
        'deliveryType': deliveryType.name,
        'expectedBy': expectedBy.toIso8601String(),
        'payment': payment,
        'cashOnDelivery': cashOnDelivery,
        'fromCart': fromCart,
        'status': status.name,
        'statusTimes': <String, String>{
          for (final MapEntry<OrderStatus, DateTime> e in statusTimes.entries)
            e.key.name: e.value.toIso8601String(),
        },
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        lines: (json['lines'] as List<dynamic>)
            .map((dynamic l) => OrderLine.fromJson(l as Map<String, dynamic>))
            .toList(),
        bill: Bill.fromJson(json['bill'] as Map<String, dynamic>),
        address: Address.fromJson(json['address'] as Map<String, dynamic>),
        deliveryType: DeliveryType.values.byName(json['deliveryType'] as String),
        expectedBy: DateTime.parse(json['expectedBy'] as String),
        payment: json['payment'] as String,
        cashOnDelivery: json['cashOnDelivery'] as bool,
        fromCart: json['fromCart'] as bool,
        status: OrderStatus.values.byName(json['status'] as String),
        statusTimes: <OrderStatus, DateTime>{
          for (final MapEntry<String, dynamic> e
              in (json['statusTimes'] as Map<String, dynamic>).entries)
            OrderStatus.values.byName(e.key): DateTime.parse(e.value as String),
        },
      );
}
