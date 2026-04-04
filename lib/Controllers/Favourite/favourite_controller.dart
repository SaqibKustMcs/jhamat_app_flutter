import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Models/Product/product_model.dart';
import '../../Services/Api/favourite_api_service.dart';

class FavouriteController extends GetxController {
  final _api = FavouriteApiService();

  final RxList<String> wishlistIds = <String>[].obs;
  final RxList<ProductModel> wishlistProducts = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;

  // Tracks which product IDs are currently being toggled (to prevent double-taps)
  final Set<String> _pendingToggles = {};

  static Future<bool> _hasAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString('jwtToken');
    return t != null && t.isNotEmpty && t != 'null';
  }

  @override
  void onInit() {
    super.onInit();
    // Do not call GET /auth/wishlist here — controller is created at app start (splash).
  }

  bool isFavourite(String? productId) {
    if (productId == null || productId.isEmpty) return false;
    return wishlistIds.contains(productId);
  }

  bool isToggling(String? productId) {
    if (productId == null) return false;
    return _pendingToggles.contains(productId);
  }

  Future<void> toggleFavourite(String productId, {ProductModel? product}) async {
    if (_pendingToggles.contains(productId)) return;

    if (!await _hasAuthToken()) {
      Fluttertoast.showToast(
        msg: 'Please sign in to use your wishlist',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.grey.shade800,
        textColor: Colors.white,
      );
      return;
    }

    _pendingToggles.add(productId);

    final wasInWishlist = wishlistIds.contains(productId);

    // Optimistic update
    if (wasInWishlist) {
      wishlistIds.remove(productId);
      wishlistProducts.removeWhere((p) => p.id == productId);
    } else {
      wishlistIds.add(productId);
      if (product != null && !wishlistProducts.any((p) => p.id == productId)) {
        wishlistProducts.add(product);
      }
    }

    try {
      final response = await _api.toggleFavourite(productId);

      if (response != null) {
        // Sync IDs with server response
        final serverIds = response['wishlistIds'];
        if (serverIds is List) {
          wishlistIds.value = List<String>.from(serverIds);
        }

        Fluttertoast.showToast(
          msg: wasInWishlist ? 'Removed from wishlist' : 'Added to wishlist',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor:
              wasInWishlist ? Colors.grey.shade700 : Colors.green.shade600,
          textColor: Colors.white,
        );

        // If newly added and product is known but not yet in list, add it
        if (!wasInWishlist && product != null) {
          if (!wishlistProducts.any((p) => p.id == productId)) {
            wishlistProducts.add(product);
          }
        }
      } else {
        // Revert on failure
        _revert(wasInWishlist, productId, product);
      }
    } catch (e) {
      _revert(wasInWishlist, productId, product);
    } finally {
      _pendingToggles.remove(productId);
      // ignore: invalid_use_of_protected_member
      wishlistIds.refresh();
    }
  }

  void _revert(bool wasInWishlist, String productId, ProductModel? product) {
    if (wasInWishlist) {
      if (!wishlistIds.contains(productId)) wishlistIds.add(productId);
      if (product != null && !wishlistProducts.any((p) => p.id == productId)) {
        wishlistProducts.add(product);
      }
    } else {
      wishlistIds.remove(productId);
      wishlistProducts.removeWhere((p) => p.id == productId);
    }
    Fluttertoast.showToast(
      msg: 'Something went wrong. Please try again.',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red.shade600,
      textColor: Colors.white,
    );
  }

  Future<void> fetchWishlist() async {
    if (!await _hasAuthToken()) {
      wishlistIds.clear();
      wishlistProducts.clear();
      isLoading.value = false;
      return;
    }
    try {
      isLoading.value = true;
      final result = await _api.getWishlist();
      if (result != null) {
        wishlistIds.value = result.ids;
        wishlistProducts.value = result.products;
      }
    } catch (e) {
      print('❌ Fetch wishlist error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
