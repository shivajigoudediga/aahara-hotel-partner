class MenuItem {
  final String id;
  final String hotelId;
  final String categoryId;
  final String name;
  final String? description;
  final double price;
  final List<String>? imageUrls;
  final bool isAvailable;
  final bool isVeg;
  final int? preparationTime;
  final DateTime createdAt;
  final DateTime? updatedAt;

  MenuItem({
    required this.id,
    required this.hotelId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrls,
    required this.isAvailable,
    required this.isVeg,
    this.preparationTime,
    required this.createdAt,
    this.updatedAt,
  });
}
