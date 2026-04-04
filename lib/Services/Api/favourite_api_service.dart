import 'package:cloth_shop_flutter/Services/dataService.dart';
import '../../Models/Product/product_model.dart';

class FavouriteApiService {
  /// Toggle a product in the current user's wishlist.
  /// Returns the server response map on success, or null on failure.
  Future<Map<String, dynamic>?> toggleFavourite(String productId) async {
    try {
      final result = await DataService()
          .genericDioPostCall('/auth/wishlist/toggle/$productId');
      if (result != null &&
          result.statusCode != null &&
          result.statusCode! <= 201) {
        return result.data is Map
            ? Map<String, dynamic>.from(result.data as Map)
            : null;
      }
      return null;
    } catch (e) {
      print('❌ Toggle favourite error: $e');
      return null;
    }
  }

  /// Fetch the current user's wishlist: both IDs and full product objects.
  Future<({List<String> ids, List<ProductModel> products})?> getWishlist() async {
    try {
      final result =
          await DataService().genericDioGetCall('/auth/wishlist');
      if (result != null &&
          result.statusCode != null &&
          result.statusCode! <= 201 &&
          result.data != null) {
        final data = result.data;

        final rawIds = data['wishlistIds'];
        final ids =
            rawIds is List ? List<String>.from(rawIds) : <String>[];

        final rawProducts = data['products'];
        final products = rawProducts is List
            ? (rawProducts as List)
                .map((p) {
                  try {
                    return ProductModel.fromJson(
                        p is Map<String, dynamic> ? p : Map<String, dynamic>.from(p as Map));
                  } catch (_) {
                    return null;
                  }
                })
                .whereType<ProductModel>()
                .toList()
            : <ProductModel>[];

        return (ids: ids, products: products);
      }
      return null;
    } catch (e) {
      print('❌ Get wishlist error: $e');
      return null;
    }
  }
}
