class Order {
  final String id;
  final String hotelId;
  final String customerId;
  final List<OrderItem> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? deliveryAddress;
  final String? customerName;
  final String? customerPhone;

  Order({
    required this.id,
    required this.hotelId,
    required this.customerId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.deliveryAddress,
    this.customerName,
    this.customerPhone,
  });
}

class OrderItem {
  final String id;
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;

  OrderItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
  });
}

enum OrderStatus {
  newOrder,
  accepted,
  preparing,
  readyForPickup,
  pickedUp,
  delivered,
  cancelled,
}
