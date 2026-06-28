import 'package:aahar_hotel_partner/core/constants/app_constants.dart';
import 'package:aahar_hotel_partner/core/network/dio_client.dart';
import 'package:dio/dio.dart';

class MenuRepository {
  final DioClient dioClient;

  MenuRepository(this.dioClient);

  Future<List<Map<String, dynamic>>> getMenuItems(String hotelId) async {
    final response = await dioClient.get(
      '${AppConstants.menuEndpoint}/hotel/$hotelId',
    );
    final data = response.data;
    if (data is List) {
      return data
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  Future<List<Map<String, dynamic>>> getCategories(String hotelId) async {
    final response = await dioClient.get('/categories/hotel/$hotelId');
    final data = response.data;
    if (data is List) {
      return data
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> createCategory({
    required String hotelId,
    required String name,
    required int displayOrder,
  }) async {
    final response = await dioClient.post(
      '/categories',
      data: {'hotelId': hotelId, 'name': name, 'displayOrder': displayOrder},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> createMenuItem({
    required String hotelId,
    required String categoryId,
    required String name,
    required String description,
    required double price,
    required bool isVeg,
    required bool isAvailable,
    required int? preparationTime,
    required List<String> imageUrls,
    required List<String> variants,
    required List<String> addOns,
    required int? stockQuantity,
  }) async {
    final response = await dioClient.post(
      AppConstants.menuEndpoint,
      data: {
        'hotelId': hotelId,
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'imageUrls': imageUrls,
        'isAvailable': isAvailable,
        'isVeg': isVeg,
        'preparationTime': preparationTime,
        'variants': variants,
        'addOns': addOns,
        'stockQuantity': stockQuantity,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<String> uploadMenuItemImage({
    required List<int> bytes,
    required String fileName,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final response = await dioClient.dio.post(
      '/uploads/menu-items',
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return data['imageUrl']?.toString() ?? '';
  }

  Future<void> updateMenuItemAvailability({
    required Map<String, dynamic> item,
    required bool isAvailable,
  }) async {
    final updatedItem = Map<String, dynamic>.from(item);
    updatedItem['isAvailable'] = isAvailable;
    await dioClient.put(
      '${AppConstants.menuEndpoint}/${item['id']}',
      data: updatedItem,
    );
  }
}
