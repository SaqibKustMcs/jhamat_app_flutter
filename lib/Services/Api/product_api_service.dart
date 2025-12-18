import 'package:cloth_shop_flutter/Services/dataService.dart';

import '../../Models/Product/product_model.dart';

/// ProductApiService - Handles all product-related API calls
class ProductApiService {
  /// Get all products for a specific shop
  Future<List<ProductModel>> getShopProducts(String shopId) async {
    List<ProductModel> products = [];

    try {
      print('📦 Fetching products for shop: $shopId');

      await DataService()
          .genericDioGetCall('/products/shop/$shopId')
          .then((value) {
            if (value != null && value.statusCode != null) {
              if (value.statusCode! <= 201) {
                print('✅ Shop products fetched successfully');
                print('📦 Response data: ${value.data}');
                
                // Check if response has data wrapper
                var productsData = value.data;
                if (value.data is Map && value.data['data'] != null) {
                  productsData = value.data['data'];
                  print('📦 Extracted data from wrapper: $productsData');
                }
                
                // Check if data has products array
                if (productsData is Map && productsData['products'] != null) {
                  productsData = productsData['products'];
                  print('📦 Extracted products array: $productsData');
                }
                
                if (productsData != null && productsData is List) {
                  try {
                    products = (productsData as List).map((item) {
                      try {
                        return ProductModel.fromJson(item);
                      } catch (e) {
                        print('❌ Error parsing product item: $e');
                        print('   Product data: $item');
                        rethrow;
                      }
                    }).toList();
                    print('✅ Parsed ${products.length} products');
                    if (products.isNotEmpty) {
                      print('   First product: ${products[0].name} (ID: ${products[0].id})');
                    }
                  } catch (e) {
                    print('❌ Error parsing products list: $e');
                    products = [];
                  }
                } else {
                  print('ℹ️ No products found or empty list');
                  products = [];
                }
              } else {
                print('⚠️ Shop products fetch failed with status: ${value.statusCode}');
              }
            }
          })
          .catchError((err) {
            print('❌ Get Shop Products Service Error: $err');
            print('Error type: ${err.runtimeType}');
            products = [];
          });
    } catch (e) {
      print('❌ Get Shop Products Exception: $e');
      products = [];
    }

    return products;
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

  /// Get featured products with query parameters
  Future<List<ProductModel>> getFeaturedProducts({
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    int limit = 10,
    int offset = 0,
    bool isFeatured = true,
  }) async {
    List<ProductModel> products = [];

    try {
      print('🌟 Fetching featured products...');
      print('   sortBy: $sortBy, sortOrder: $sortOrder, limit: $limit, offset: $offset, isFeatured: $isFeatured');

      final queryParams = 'sortBy=$sortBy&sortOrder=$sortOrder&limit=$limit&offset=$offset&isFeatured=$isFeatured';
      
      await DataService()
          .genericDioGetCall('/products?$queryParams')
          .then((value) {
            if (value != null && value.statusCode != null) {
              if (value.statusCode! <= 201) {
                print('✅ Featured products fetched successfully');
                print('📦 Response data: ${value.data}');
                
                // Check if response has data wrapper
                var productsData = value.data;
                if (value.data is Map && value.data['data'] != null) {
                  productsData = value.data['data'];
                  print('📦 Extracted data from wrapper: $productsData');
                }
                
                // Check if data has products array
                if (productsData is Map && productsData['products'] != null) {
                  productsData = productsData['products'];
                  print('📦 Extracted products array: $productsData');
                }
                
                if (productsData != null && productsData is List) {
                  try {
                    products = (productsData as List).map((item) {
                      try {
                        return ProductModel.fromJson(item);
                      } catch (e) {
                        print('❌ Error parsing product item: $e');
                        print('   Product data: $item');
                        rethrow;
                      }
                    }).toList();
                    print('✅ Parsed ${products.length} featured products');
                    if (products.isNotEmpty) {
                      print('   First product: ${products[0].name} (ID: ${products[0].id})');
                    }
                  } catch (e) {
                    print('❌ Error parsing products list: $e');
                    products = [];
                  }
                } else {
                  print('ℹ️ No featured products found or empty list');
                  products = [];
                }
              } else {
                print('⚠️ Featured products fetch failed with status: ${value.statusCode}');
              }
            }
          })
          .catchError((err) {
            print('❌ Get Featured Products Service Error: $err');
            print('Error type: ${err.runtimeType}');
            products = [];
          });
    } catch (e) {
      print('❌ Get Featured Products Exception: $e');
      products = [];
    }

    return products;
  }
}
