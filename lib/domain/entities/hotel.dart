class Hotel {
  final String id;
  final String name;
  final String ownerName;
  final String phoneNumber;
  final String email;
  final String address;
  final String gstNumber;
  final String fssaiLicenseNumber;
  final String? logoUrl;
  final String? bannerUrl;
  final String? description;
  final String? openingHours;
  final String? closingHours;
  final double? deliveryRadius;

  Hotel({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phoneNumber,
    required this.email,
    required this.address,
    required this.gstNumber,
    required this.fssaiLicenseNumber,
    this.logoUrl,
    this.bannerUrl,
    this.description,
    this.openingHours,
    this.closingHours,
    this.deliveryRadius,
  });
}
