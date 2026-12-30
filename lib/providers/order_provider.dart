import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/address.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../utils/pricing.dart';
import '../utils/storage.dart';
import 'user_provider.dart';

/// Orders and the coin movements tied to them: coins are redeemed when an
/// order is placed, refunded if it is cancelled, and earned on delivery.
class OrderProvider extends ChangeNotifier {
  OrderProvider(this._storage) {
    load();
  }

  static const String _key = 'orders';

  final Storage _storage;
  final Random _random = Random();
  List<Order> _orders = <Order>[];

  void load() {
    _orders = _storage.readItems(_key, Order.fromJson);
    notifyListeners();
  }

  /// Newest first.
  List<Order> get orders => List<Order>.unmodifiable(_orders);

  Order? byId(String id) {
    for (final Order order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Order place({
    required List<OrderLine> lines,
    required Bill bill,
    required Address address,
    required DeliveryType deliveryType,
    required DateTime expectedBy,
    required String payment,
    required bool cashOnDelivery,
    required bool fromCart,
    required UserProvider user,
  }) {
    final DateTime now = DateTime.now();
    final Order order = Order(
      id: _newId(),
      createdAt: now,
      lines: lines,
      bill: bill,
      address: address,
      deliveryType: deliveryType,
      expectedBy: expectedBy,
      payment: payment,
      cashOnDelivery: cashOnDelivery,
      fromCart: fromCart,
      status: OrderStatus.placed,
      statusTimes: <OrderStatus, DateTime>{OrderStatus.placed: now},
    );
    _orders.insert(0, order);
    user.redeemCoins(bill.coinsDiscount, 'Redeemed on ${order.id}');
    _commit();
    return order;
  }

  /// Moves an active order one step along the timeline.
  void advance(String id, UserProvider user) {
    final Order? order = byId(id);
    if (order == null || !order.canAdvance) return;
    final OrderStatus next = OrderStatus
        .timeline[OrderStatus.timeline.indexOf(order.status) + 1];
    _replace(order.withStatus(next, DateTime.now()));
    if (next == OrderStatus.delivered) {
      user.earnCoins(order.coinsEarnable, 'Earned on ${order.id}');
    }
  }

  void cancel(String id, UserProvider user) {
    final Order? order = byId(id);
    if (order == null || !order.canCancel) return;
    _replace(order.withStatus(OrderStatus.cancelled, DateTime.now()));
    user.earnCoins(order.bill.coinsDiscount, 'Refund for ${order.id}');
  }

  void _replace(Order order) {
    _orders[_orders.indexWhere((Order o) => o.id == order.id)] = order;
    _commit();
  }

  String _newId() {
    String id;
    int digits = 9000;
    do {
      id = 'CRT-${1000 + _random.nextInt(digits)}';
      // Widen the range if four-digit ids get crowded.
      if (_orders.length > 4000) digits = 9000000;
    } while (byId(id) != null);
    return id;
  }

  void _commit() {
    _storage.write(_key, _orders.map((Order o) => o.toJson()).toList());
    notifyListeners();
  }
}
