import 'package:dio/dio.dart';
import '../../Models/Category/category_model.dart';
import '../dataService.dart';

/// CategoryApiService - Handles all category API calls
class CategoryApiService {
  /// Create a new category
  Future<String> createCategory({
    required String name,
    required String type,
    String? shopCategoryId,
    String? productCategoryId,
    String? description,
    String? icon,
    int sortOrder = 0,
  }) async {
    var res = "";

    var data = {
      "name": name,
      "type": type,
      if (shopCategoryId != null && shopCategoryId.isNotEmpty) "shopCategoryId": shopCategoryId,
      if (productCategoryId != null && productCategoryId.isNotEmpty) "productCategoryId": productCategoryId,
      if (description != null && description.isNotEmpty) "description": description,
      if (icon != null && icon.isNotEmpty) "icon": icon,
      "sortOrder": sortOrder,
    };

    print("Create Category data: $data");

    await DataService()
        .genericDioPostCall('/category', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Category created successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Create Category Service Error: $err');
        });

    return res;
  }

  /// Get all categories
  Future<List<CategoryModel>> getAllCategories({
    String? type,
    String? shopCategoryId,
    String? productCategoryId,
    String? status,
    String? search,
  }) async {
    List<CategoryModel> categories = [];

    // Build query parameters
    Map<String, dynamic> queryParams = {};
    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (shopCategoryId != null && shopCategoryId.isNotEmpty) queryParams['shopCategoryId'] = shopCategoryId;
    if (productCategoryId != null && productCategoryId.isNotEmpty) queryParams['productCategoryId'] = productCategoryId;
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    String queryString = '';
    if (queryParams.isNotEmpty) {
      queryString = '?' + queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
    }

    print("Get Categories query: $queryString");

    await DataService()
        .genericDioGetCall('/category$queryString')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Categories fetched successfully');
            if (value.data != null && value.data is List) {
              categories = (value.data as List).map((item) => CategoryModel.fromJson(item)).toList();
              print('✅ Parsed ${categories.length} categories');
            }
          }
        })
        .catchError((err) {
          print('Get Categories Service Error: $err');
        });

    return categories;
  }

  /// Get category by ID
  Future<CategoryModel?> getCategoryById(String id) async {
    CategoryModel? category;

    await DataService()
        .genericDioGetCall('/category/$id')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Category fetched successfully');
            if (value.data != null) {
              category = CategoryModel.fromJson(value.data);
            }
          }
        })
        .catchError((err) {
          print('Get Category Service Error: $err');
        });

    return category;
  }

  /// Get categories by type
  Future<List<CategoryModel>> getCategoriesByType(String type) async {
    List<CategoryModel> categories = [];

    await DataService()
        .genericDioGetCall('/category/type/$type')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Categories by type fetched successfully');
            if (value.data != null && value.data is List) {
              categories = (value.data as List).map((item) => CategoryModel.fromJson(item)).toList();
            }
          }
        })
        .catchError((err) {
          print('Get Categories By Type Service Error: $err');
        });

    return categories;
  }

  /// Update category
  Future<String> updateCategory({
    required String id,
    String? name,
    String? description,
    String? icon,
    String? status,
    int? sortOrder,
  }) async {
    var res = "";

    var data = {};
    if (name != null && name.isNotEmpty) data['name'] = name;
    if (description != null) data['description'] = description;
    if (icon != null) data['icon'] = icon;
    if (status != null && status.isNotEmpty) data['status'] = status;
    if (sortOrder != null) data['sortOrder'] = sortOrder;

    print("Update Category data: $data");

    await DataService()
        .genericDioPutCall('/category/$id', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Category updated successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Update Category Service Error: $err');
        });

    return res;
  }

  /// Delete category
  Future<String> deleteCategory(String id) async {
    var res = "";

    await DataService()
        .genericDioDeleteCall('/category/$id')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Category deleted successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Delete Category Service Error: $err');
        });

    return res;
  }

  /// Get category hierarchy
  Future<List<dynamic>> getCategoryHierarchy() async {
    List<dynamic> hierarchy = [];

    await DataService()
        .genericDioGetCall('/category/hierarchy/all')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Category hierarchy fetched successfully');
            if (value.data != null && value.data is List) {
              hierarchy = value.data as List;
            }
          }
        })
        .catchError((err) {
          print('Get Category Hierarchy Service Error: $err');
        });

    return hierarchy;
  }
}











