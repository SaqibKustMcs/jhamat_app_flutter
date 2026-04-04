import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kGoogleApiKey = 'AIzaSyCK6Qi-03sumx8A9TcjykuSSMb4HM8bw5Y';

const _kAddressKey = 'delivery_address';
const _kLatKey = 'delivery_lat';
const _kLngKey = 'delivery_lng';

class PlaceSuggestion {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  PlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    final fmt = json['structured_formatting'] ?? {};
    return PlaceSuggestion(
      placeId: json['place_id'] ?? '',
      description: json['description'] ?? '',
      mainText: fmt['main_text'] ?? json['description'] ?? '',
      secondaryText: fmt['secondary_text'] ?? '',
    );
  }
}

class DeliveryAddressController extends GetxController {
  final RxString deliveryAddress = 'Set delivery address'.obs;
  final RxDouble latitude = 0.0.obs;
  final RxDouble longitude = 0.0.obs;
  final RxBool isLoadingLocation = false.obs;
  final RxBool isLoadingSuggestions = false.obs;
  final RxList<PlaceSuggestion> suggestions = <PlaceSuggestion>[].obs;

  final _dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _loadSavedAddress();
  }

  Future<void> _loadSavedAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kAddressKey);
    if (saved != null && saved.isNotEmpty) {
      deliveryAddress.value = saved;
      latitude.value = prefs.getDouble(_kLatKey) ?? 0.0;
      longitude.value = prefs.getDouble(_kLngKey) ?? 0.0;
    }
  }

  Future<void> setAddress(String address, {double? lat, double? lng}) async {
    deliveryAddress.value = address;
    if (lat != null) latitude.value = lat;
    if (lng != null) longitude.value = lng;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAddressKey, address);
    if (lat != null) await prefs.setDouble(_kLatKey, lat);
    if (lng != null) await prefs.setDouble(_kLngKey, lng);
  }

  // ── Google Places Autocomplete ──────────────────────────────────────────────

  Future<void> searchPlaces(String query) async {
    if (query.trim().length < 2) {
      suggestions.clear();
      return;
    }
    try {
      isLoadingSuggestions.value = true;
      final res = await _dio.get(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json',
        queryParameters: {
          'input': query,
          'key': kGoogleApiKey,
          'types': 'geocode',
          'language': 'en',
        },
      );
      if (res.statusCode == 200) {
        final predictions = res.data['predictions'] as List? ?? [];
        suggestions.value = predictions
            .map((p) => PlaceSuggestion.fromJson(p as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      suggestions.clear();
    } finally {
      isLoadingSuggestions.value = false;
    }
  }

  Future<void> selectPlace(PlaceSuggestion place) async {
    try {
      final res = await _dio.get(
        'https://maps.googleapis.com/maps/api/place/details/json',
        queryParameters: {
          'place_id': place.placeId,
          'key': kGoogleApiKey,
          'fields': 'geometry,formatted_address',
        },
      );
      if (res.statusCode == 200) {
        final result = res.data['result'];
        final loc = result['geometry']['location'];
        await setAddress(
          result['formatted_address'] as String,
          lat: (loc['lat'] as num).toDouble(),
          lng: (loc['lng'] as num).toDouble(),
        );
      }
    } catch (_) {
      await setAddress(place.description);
    } finally {
      suggestions.clear();
    }
  }

  /// Reverse geocode lat/lng via REST — no plugin dependency.
  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final res = await _dio.get(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {
          'latlng': '$lat,$lng',
          'key': kGoogleApiKey,
        },
      );
      if (res.statusCode == 200) {
        final results = res.data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.first['formatted_address'] as String;
        }
      }
    } catch (_) {}
    return 'Unknown location';
  }

  // ── Current device location ─────────────────────────────────────────────────

  Future<bool> getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;

      // 1. Check/request permission via permission_handler for better UX
      final status = await Permission.locationWhenInUse.request();
      if (status.isDenied) {
        _toast('Location permission denied', Colors.orange.shade700);
        return false;
      }
      if (status.isPermanentlyDenied) {
        _toast('Enable location in Settings', Colors.red.shade600, long: true);
        await openAppSettings();
        return false;
      }

      // 2. Check service
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _toast('Please enable location services', Colors.orange.shade700);
        return false;
      }

      // 3. Get GPS position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 15),
        ),
      );

      // 4. Reverse geocode via REST (no geocoding plugin needed)
      final address = await reverseGeocode(position.latitude, position.longitude);
      await setAddress(address, lat: position.latitude, lng: position.longitude);
      return true;
    } on MissingPluginException {
      _toast('Please fully restart the app and try again', Colors.red.shade600, long: true);
      return false;
    } catch (e) {
      print('❌ getCurrentLocation error: $e');
      _toast('Could not get your location', Colors.red.shade600);
      return false;
    } finally {
      isLoadingLocation.value = false;
    }
  }

  void clearSuggestions() => suggestions.clear();

  void _toast(String msg, Color bg, {bool long = false}) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: long ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: bg,
      textColor: Colors.white,
    );
  }
}
