import 'package:cloth_shop_flutter/Services/dataService.dart';

import '../../Models/Product/product_model.dart';

/// Pagination result returned by paginated product calls.
class PaginatedProducts {
  final List<ProductModel> products;
  final int total;
  PaginatedProducts({required this.products, required this.total});
}

/// ProductApiService - Handles all product-related API calls
class ProductApiService {
  /// Get all products for a specific shop (paginated).
  Future<PaginatedProducts> getShopProducts(String shopId, {int limit = 20, int offset = 0}) async {
    List<ProductModel> products = [];
    int total = 0;
    try {
      await DataService()
          .genericDioGetCall('/products/shop/$shopId?limit=$limit&offset=$offset')
          .then((value) {
            if (value != null && value.statusCode != null && value.statusCode! <= 201) {
              var data = value.data;
              if (data is Map && data['data'] != null) data = data['data'];
              if (data is Map) {
                total = (data['total'] as num?)?.toInt() ?? 0;
                var list = data['products'];
                if (list is List) {
                  products = list.map((item) {
                    try { return ProductModel.fromJson(item); } catch (_) { return null; }
                  }).whereType<ProductModel>().toList();
                }
              }
            }
          })
          .catchError((_) {});
    } catch (_) {}
    return PaginatedProducts(products: products, total: total);
  }

  /// Get a single product by ID
  Future<ProductModel?> getProductById(String productId) async {
    ProductModel? product;

    try {
      print('📦 Fetching product: $productId');

      await DataService()
          .genericDioGetCall('/products/$productId')
          .then((value) {
            if (value != null && value.statusCode != null) {
              if (value.statusCode! <= 201) {
                print('✅ Product fetched successfully');
                print('📦 Response data: ${value.data}');
                
                // Check if response has data wrapper
                var productData = value.data;
                if (value.data is Map && value.data['data'] != null) {
                  productData = value.data['data'];
                  print('📦 Extracted data from wrapper: $productData');
                }
                
                if (productData != null) {
                  try {
                    product = ProductModel.fromJson(productData);
                    print('✅ Product parsed: ${product?.name} (ID: ${product?.id})');
                  } catch (e) {
                    print('❌ Error parsing product: $e');
                    product = null;
                  }
                }
              } else {
                print('⚠️ Product fetch failed with status: ${value.statusCode}');
              }
            }
          })
          .catchError((err) {
            print('❌ Get Product Service Error: $err');
            product = null;
          });
    } catch (e) {
      print('❌ Get Product Exception: $e');
      product = null;
    }

    return product;
  }

  /// Create a new product
  Future<bool> createProduct({
    required String shopId,
    required String shopCategoryId,
    required String productCategoryId,
    required String name,
    required List<String> images,
    required double price,
    required int stock,
    String? subCategoryId,
    String? description,
    String? video,
    double? discountPrice,
    String? currency,
    String? sku,
    String? unit,
    String? status,
    List<String>? tags,
    bool? isFeatured,
    double? weight,
    Map<String, dynamic>? dimensions,
    String? warranty,
    String? brand,
    String? model,
    String? color,
    String? size,
    String? material,
    String? condition,
  }) async {
    try {
      print('📦 Creating product: $name');
      print('   Shop ID: $shopId');
      print('   Shop Category: $shopCategoryId');
      print('   Product Category: $productCategoryId');
      print('   Images: ${images.length}');
      print('   Price: $price');
      print('   Stock: $stock');

      final body = {
        'shopId': shopId,
        'shopCategoryId': shopCategoryId,
        'productCategoryId': productCategoryId,
        'name': name,
        'images': images,
        'price': price,
        'stock': stock,
        if (subCategoryId != null) 'subCategoryId': subCategoryId,
        if (description != null) 'description': description,
        if (video != null) 'video': video,
        if (discountPrice != null) 'discountPrice': discountPrice,
        'currency': currency ?? 'PKR',
        if (sku != null) 'sku': sku,
        if (unit != null) 'unit': unit,
        if (status != null) 'status': status,
        if (tags != null) 'tags': tags,
        if (isFeatured != null) 'isFeatured': isFeatured,
        if (weight != null) 'weight': weight,
        if (dimensions != null) 'dimensions': dimensions,
        if (warranty != null) 'warranty': warranty,
        if (brand != null) 'brand': brand,
        if (model != null) 'model': model,
        if (color != null) 'color': color,
        if (size != null) 'size': size,
        if (material != null) 'material': material,
        if (condition != null) 'condition': condition,
      };
      
      print('📦 Request body: $body');

        final result = await DataService().genericDioPostCall('/products', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Product created successfully');
        return true;
      } else {
        print('⚠️ Product creation failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Create Product Exception: $e');
      return false;
    }
  }

  /// Update a product
  Future<bool> updateProduct({
    required String productId,
    String? name,
    String? description,
    List<String>? images,
    String? video,
    double? price,
    double? discountPrice,
    int? stock,
    String? status,
    List<String>? tags,
    bool? isFeatured,
  }) async {
    try {
      print('📦 Updating product: $productId');

      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (images != null) body['images'] = images;
      if (video != null) body['video'] = video;
      if (price != null) body['price'] = price;
      if (discountPrice != null) body['discountPrice'] = discountPrice;
      if (stock != null) body['stock'] = stock;
      if (status != null) body['status'] = status;
      if (tags != null) body['tags'] = tags;
      if (isFeatured != null) body['isFeatured'] = isFeatured;

        final result = await DataService().genericDioPutCall('/products/$productId', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Product updated successfully');
        return true;
      } else {
        print('⚠️ Product update failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Update Product Exception: $e');
      return false;
    }
  }

  /// Delete a product
  Future<bool> deleteProduct(String productId) async {
    try {
      print('📦 Deleting product: $productId');

      final result = await DataService().genericDioDeleteCall('/products/$productId');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Product deleted successfully');
        return true;
      } else {
        print('⚠️ Product deletion failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Delete Product Exception: $e');
      return false;
    }
  }

  /// Get featured products.
  /// Uses the dedicated GET /products/featured/list endpoint which returns
  /// { success, message, data: [...] } — a plain array under `data`.
  /// Supports client-side pagination via `offset`.
  Future<PaginatedProducts> getFeaturedProducts({int limit = 10, int offset = 0}) async {
    List<ProductModel> _all = [];
    try {
      // The dedicated endpoint fetches all featured products up to `limit + offset`
      // so we can slice client-side. We request enough to cover the requested page.
      final fetchLimit = limit + offset;
      await DataService()
          .genericDioGetCall('/products/featured/list?limit=$fetchLimit')
          .then((value) {
            if (value != null && value.statusCode != null && value.statusCode! <= 201) {
              var data = value.data;
              // Unwrap outer { success, message, data: ... }
              if (data is Map && data['data'] != null) data = data['data'];
              // data is now either a List directly or { products: [...], total: N }
              List rawList = [];
              if (data is List) {
                rawList = data;
              } else if (data is Map && data['products'] is List) {
                rawList = data['products'] as List;
              }
              _all = rawList.map((item) {
                try { return ProductModel.fromJson(item as Map<String, dynamic>); } catch (_) { return null; }
              }).whereType<ProductModel>().toList();
            }
          })
          .catchError((_) {});
    } catch (_) {}

    // Client-side slice for the requested page
    final page = _all.skip(offset).take(limit).toList();
    return PaginatedProducts(products: page, total: _all.length);
  }

  /// Get products filtered by shop category or product (sub) category (paginated).
  Future<PaginatedProducts> getProductsByCategory({
    String? shopCategoryId,
    String? productCategoryId,
    int limit = 20,
    int offset = 0,
  }) async {
    List<ProductModel> products = [];
    int total = 0;
    try {
      final params = StringBuffer('/products?status=ACTIVE&limit=$limit&offset=$offset');
      if (shopCategoryId != null && shopCategoryId.isNotEmpty) params.write('&shopCategoryId=$shopCategoryId');
      if (productCategoryId != null && productCategoryId.isNotEmpty) params.write('&productCategoryId=$productCategoryId');

      await DataService()
          .genericDioGetCall(params.toString())
          .then((value) {
            if (value != null && value.statusCode != null && value.statusCode! <= 201) {
              var data = value.data;
              if (data is Map && data['data'] != null) data = data['data'];
              if (data is Map) {
                total = (data['total'] as num?)?.toInt() ?? 0;
                var list = data['products'];
                if (list is List) {
                  products = list.map((item) {
                    try { return ProductModel.fromJson(item as Map<String, dynamic>); } catch (_) { return null; }
                  }).whereType<ProductModel>().toList();
                }
              }
            }
          })
          .catchError((_) {});
    } catch (_) {}
    return PaginatedProducts(products: products, total: total);
  }

  /// Search products by name, description, brand or tags (paginated).
  Future<PaginatedProducts> searchProducts(String query, {int limit = 20, int offset = 0}) async {
    List<ProductModel> products = [];
    int total = 0;
    try {
      final q = query.trim();
      final searchParam = q.isNotEmpty ? '&search=${Uri.encodeComponent(q)}' : '';
      await DataService()
          .genericDioGetCall('/products?status=ACTIVE&limit=$limit&offset=$offset$searchParam')
          .then((value) {
            if (value != null && value.statusCode != null && value.statusCode! <= 201) {
              var data = value.data;
              if (data is Map && data['data'] != null) data = data['data'];
              if (data is Map) {
                total = (data['total'] as num?)?.toInt() ?? 0;
                var list = data['products'];
                if (list is List) {
                  products = list.map((item) {
                    try { return ProductModel.fromJson(item as Map<String, dynamic>); } catch (_) { return null; }
                  }).whereType<ProductModel>().toList();
                }
              }
            }
          })
          .catchError((_) {});
    } catch (_) {}
    return PaginatedProducts(products: products, total: total);
  }
}
