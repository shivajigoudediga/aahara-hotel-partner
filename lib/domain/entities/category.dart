class Category {
  final String id;
  final String hotelId;
  final String name;
  final String? imageUrl;
  final int? displayOrder;

  Category({
    required this.id,
    required this.hotelId,
    required this.name,
    this.imageUrl,
    this.displayOrder,
  });
}
