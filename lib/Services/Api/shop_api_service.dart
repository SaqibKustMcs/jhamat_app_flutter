import 'package:dio/dio.dart';
import '../../Models/Shop/shop_model.dart';
import '../../Models/Shop/village_model.dart';
import '../../Models/Category/category_model.dart';
import '../dataService.dart';

/// ShopApiService - Handles all shop-related API calls
class ShopApiService {
  /// Get villages with filters
  Future<List<VillageModel>> getVillages({String? status, String? search}) async {
    List<VillageModel> villages = [];

    // Build query parameters
    Map<String, dynamic> queryParams = {};
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    String queryString = '';
    if (queryParams.isNotEmpty) {
      queryString = '?' + queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
    }

    print("Get Villages query: $queryString");

    await DataService()
        .genericDioGetCall('/villages$queryString')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Villages fetched successfully');
            if (value.data != null && value.data is List) {
              villages = (value.data as List).map((item) {
                print('📍 Village item from API: $item');
                return VillageModel.fromJson(item);
              }).toList();
              print('✅ Parsed ${villages.length} villages');
              // Print first village to verify structure
              if (villages.isNotEmpty) {
                print('📍 First village: ${villages[0].toString()}');
              }
            }
          }
        })
        .catchError((err) {
          print('Get Villages Service Error: $err');
        });

    return villages;
  }

  /// Get shop categories with filters
  Future<List<CategoryModel>> getShopCategories({String? search}) async {
    List<CategoryModel> categories = [];

    // Build query parameters
    Map<String, dynamic> queryParams = {'type': 'SHOP_CATEGORY', 'status': 'ACTIVE'};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    String queryString = '?' + queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');

    print("Get Shop Categories query: $queryString");

    await DataService()
        .genericDioGetCall('/category$queryString')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop categories fetched successfully');
            if (value.data != null && value.data is List) {
              categories = (value.data as List).map((item) {
                print('📁 Category item from API: $item');
                return CategoryModel.fromJson(item);
              }).toList();
              print('✅ Parsed ${categories.length} shop categories');
              // Print first category to verify structure
              if (categories.isNotEmpty) {
                print('📁 First category: id=${categories[0].id}, name=${categories[0].name}');
              }
            }
          }
        })
        .catchError((err) {
          print('Get Shop Categories Service Error: $err');
        });

    return categories;
  }

  /// Create a new shop
  Future<String> createShop({
    required String shopName,
    required String villageId,
    required String categoryId,
    String? profileImage,
    String? coverImage,
    String? description,
  }) async {
    var res = "";

    var data = {
      "shopName": shopName,
      "villageId": villageId,
      "categoryId": categoryId,
      if (profileImage != null && profileImage.isNotEmpty) "profileImage": profileImage,
      if (coverImage != null && coverImage.isNotEmpty) "coverImage": coverImage,
      if (description != null && description.isNotEmpty) "description": description,
    };

    print("Create Shop data: $data");

    await DataService()
        .genericDioPostCall('/shop/create', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop created successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Create Shop Service Error: $err');
        });

    return res;
  }

  /// Get user's shops
  Future<List<ShopModel>> getMyShops() async {
    List<ShopModel> shops = [];

    await DataService()
        .genericDioGetCall('/shop/my-shops')
        .then((value) {
          if (value != null && value.statusCode != null) {
            // Handle success response (200, 201)
            if (value.statusCode! <= 201) {
              print('✅ My shops fetched successfully');
              if (value.data != null && value.data is List) {
                try {
                  print('📦 Raw shop data: ${value.data}');
                  shops = (value.data as List).map((item) {
                    try {
                      return ShopModel.fromJson(item);
                    } catch (e) {
                      print('❌ Error parsing shop item: $e');
                      print('   Shop data: $item');
                      rethrow;
                    }
                  }).toList();
                  print('✅ Parsed ${shops.length} shops');
                  if (shops.isNotEmpty) {
                    print('   First shop: ${shops[0].shopName} (ID: ${shops[0].id})');
                  }
                } catch (e) {
                  print('❌ Error parsing shops list: $e');
                  shops = [];
                }
              }
            } 
            // Handle 400 error when no shops found (backend issue)
            else if (value.statusCode == 400) {
              print('ℹ️ No shops found for user (backend returned 400)');
              // Return empty list, don't treat as error
              shops = [];
            }
          }
        })
        .catchError((err) {
          print('Get My Shops Service Error: $err');
          print('Error type: ${err.runtimeType}');
          // Return empty list on error, don't crash
          shops = [];
        });

    return shops;
  }

  /// Get all active shops
  Future<List<ShopModel>> getAllShops() async {
    List<ShopModel> shops = [];

    await DataService()
        .genericDioGetCall('/shop')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ All shops fetched successfully');
            if (value.data != null && value.data is List) {
              shops = (value.data as List).map((item) {
                return ShopModel.fromJson(item);
              }).toList();
              print('✅ Parsed ${shops.length} shops');
            }
          }
        })
        .catchError((err) {
          print('Get All Shops Service Error: $err');
        });

    return shops;
  }

  /// Get shop by ID
  Future<ShopModel?> getShopById(String shopId, {String? userId}) async {
    ShopModel? shop;

    // Build URL with optional userId query parameter for follow status
    String url = '/shop/$shopId';
    Map<String, dynamic>? queryParams;
    if (userId != null && userId.isNotEmpty) {
      queryParams = {'userId': userId};
    }

    await DataService()
        .genericDioGetCall(url, queryParameters: queryParams)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop fetched successfully');
            if (value.data != null) {
              shop = ShopModel.fromJson(value.data);
              print('✅ Shop fetched: ${shop?.shopName}, isFollowing: ${shop?.isFollowing}');
            }
          }
        })
        .catchError((err) {
          print('Get Shop By ID Service Error: $err');
        });

    return shop;
  }

  /// Update shop
  Future<String> updateShop({
    required String shopId,
    String? shopName,
    String? villageId,
    String? categoryId,
    String? profileImage,
    String? coverImage,
    String? description,
    String? status,
  }) async {
    var res = "";

    var data = <String, dynamic>{};
    if (shopName != null && shopName.isNotEmpty) data["shopName"] = shopName;
    if (villageId != null && villageId.isNotEmpty) data["villageId"] = villageId;
    if (categoryId != null && categoryId.isNotEmpty) data["categoryId"] = categoryId;
    if (profileImage != null && profileImage.isNotEmpty) data["profileImage"] = profileImage;
    if (coverImage != null && coverImage.isNotEmpty) data["coverImage"] = coverImage;
    if (description != null) data["description"] = description;
    if (status != null && status.isNotEmpty) data["status"] = status;

    print("Update Shop data: $data");

    await DataService()
        .genericDioPutCall('/shop/$shopId', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop updated successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Update Shop Service Error: $err');
        });

    return res;
  }

  /// Delete shop
  Future<String> deleteShop(String shopId) async {
    var res = "";

    await DataService()
        .genericDioDeleteCall('/shop/$shopId')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop deleted successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Delete Shop Service Error: $err');
        });

    return res;
  }

  /// Follow or unfollow a shop
  Future<Map<String, dynamic>?> toggleFollowShop(String shopId) async {
    Map<String, dynamic>? result;

    await DataService()
        .genericDioPostCall('/shop/$shopId/follow', data: {})
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop follow toggled successfully');
            if (value.data != null) {
              result = value.data is Map<String, dynamic> ? value.data : {'shop': value.data, 'isFollowing': true};
            }
          }
        })
        .catchError((err) {
          print('Toggle Follow Shop Service Error: $err');
        });

    return result;
  }

  /// Get shop followers (shop owner only)
  Future<Map<String, dynamic>?> getShopFollowers(String shopId) async {
    Map<String, dynamic>? result;

    await DataService()
        .genericDioGetCall('/shop/$shopId/followers')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Shop followers fetched successfully');
            if (value.data != null) {
              result = value.data is Map<String, dynamic> ? value.data : {'followers': value.data, 'count': 0};
            }
          }
        })
        .catchError((err) {
          print('Get Shop Followers Service Error: $err');
        });

    return result;
  }

  /// Get all shops followed by the current user
  Future<List<ShopModel>> getFollowedShops() async {
    List<ShopModel> shops = [];

    await DataService()
        .genericDioGetCall('/shop/following')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Followed shops fetched successfully');
            var data = value.data;
            List? shopsData;
            if (data is List) {
              shopsData = data;
            } else if (data is Map) {
              shopsData = (data['shops'] ?? data['data']) as List?;
            }
            if (shopsData != null) {
              shops = shopsData.map((s) {
                try {
                  return ShopModel.fromJson(
                    s is Map<String, dynamic> ? s : Map<String, dynamic>.from(s as Map),
                  );
                } catch (e) {
                  print('❌ Error parsing followed shop: $e');
                  return null;
                }
              }).whereType<ShopModel>().toList();
              print('✅ Parsed ${shops.length} followed shops');
            }
          }
        })
        .catchError((err) {
          print('Get Followed Shops Error: $err');
        });

    return shops;
  }
}
