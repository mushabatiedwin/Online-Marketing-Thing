import 'package:flutter/foundation.dart';

class OrderItem {
  final String id;
  final double amount;
  final List<OrderProduct> products;
  final DateTime dateTime;
  final String status;

  OrderItem({
    required this.id,
    required this.amount,
    required this.products,
    required this.dateTime,
    required this.status,
  });
}

class OrderProduct {
  final String id;
  final String title;
  final int quantity;
  final double price;

  OrderProduct({
    required this.id,
    required this.title,
    required this.quantity,
    required this.price,
  });
}

class OrdersProvider with ChangeNotifier {
  List<OrderItem> _orders = [];

  List<OrderItem> get orders => [..._orders];

  void addOrder(List<OrderProduct> cartProducts, double total) {
    _orders.insert(
      0,
      OrderItem(
        id: DateTime.now().toString(),
        amount: total,
        products: cartProducts,
        dateTime: DateTime.now(),
        status: 'pending',
      ),
    );
    notifyListeners();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final orderIndex = _orders.indexWhere((order) => order.id == orderId);
    if (orderIndex >= 0) {
      final updatedOrder = OrderItem(
        id: _orders[orderIndex].id,
        amount: _orders[orderIndex].amount,
        products: _orders[orderIndex].products,
        dateTime: _orders[orderIndex].dateTime,
        status: newStatus,
      );
      _orders[orderIndex] = updatedOrder;
      notifyListeners();
    }
  }

  OrderItem? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  List<OrderItem> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void clearOrders() {
    _orders = [];
    notifyListeners();
  }
}