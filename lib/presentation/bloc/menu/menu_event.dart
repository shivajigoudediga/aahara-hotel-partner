part of 'menu_bloc.dart';

abstract class MenuEvent extends Equatable {
  const MenuEvent();

  @override
  List<Object?> get props => [];
}

class MenuStarted extends MenuEvent {
  const MenuStarted();
}

class MenuRefreshed extends MenuEvent {
  const MenuRefreshed();
}

class MenuItemCreated extends MenuEvent {
  final String name;
  final String description;
  final double price;
  final bool isVeg;
  final bool isAvailable;
  final int? preparationTime;
  final String? categoryId;
  final String? categoryName;
  final List<String> imageUrls;
  final List<String> variants;
  final List<String> addOns;
  final int? stockQuantity;

  const MenuItemCreated({
    required this.name,
    required this.description,
    required this.price,
    required this.isVeg,
    required this.isAvailable,
    required this.preparationTime,
    required this.categoryId,
    required this.categoryName,
    required this.imageUrls,
    required this.variants,
    required this.addOns,
    required this.stockQuantity,
  });

  @override
  List<Object?> get props => [
    name,
    description,
    price,
    isVeg,
    isAvailable,
    preparationTime,
    categoryId,
    categoryName,
    imageUrls,
    variants,
    addOns,
    stockQuantity,
  ];
}

class MenuItemAvailabilityChanged extends MenuEvent {
  final Map<String, dynamic> item;
  final bool isAvailable;

  const MenuItemAvailabilityChanged({
    required this.item,
    required this.isAvailable,
  });

  @override
  List<Object?> get props => [item, isAvailable];
}
