import 'dart:async';

import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Address/delivery_address_controller.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  /// Push as a full-screen route and wait for result.
  static Future<void> push(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MapPickerScreen()),
    );
  }

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final DeliveryAddressController _ctrl = Get.find<DeliveryAddressController>();

  GoogleMapController? _mapController;
  Timer? _debounce;

  // Reactive state
  final RxString _address = 'Move map to select location'.obs;
  final RxBool _isGeocoding = false.obs;
  final RxBool _isPinMoving = false.obs;
  final RxBool _isLocating = false.obs;

  LatLng _center = const LatLng(33.6844, 73.0479); // Default: Islamabad
  bool _hasSavedAddress = false;

  static const _defaultZoom = 15.0;

  @override
  void initState() {
    super.initState();
    final lat = _ctrl.latitude.value;
    final lng = _ctrl.longitude.value;
    if (lat != 0.0 || lng != 0.0) {
      _center = LatLng(lat, lng);
      _hasSavedAddress = true;
    }
    if (_ctrl.deliveryAddress.value != 'Set delivery address') {
      _address.value = _ctrl.deliveryAddress.value;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  // ── Map callbacks ──────────────────────────────────────────────────────────

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (background.value.computeLuminance() < 0.5) {
      controller.setMapStyle(_darkMapStyle);
    }
    // Auto-fly to current location only if no saved address exists
    if (!_hasSavedAddress) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _goToMyLocation(silent: true));
    } else {
      // Reverse geocode saved position so address bar shows it
      _reverseGeocode(_center);
    }
  }

  void _onCameraMoveStarted() {
    _isPinMoving.value = true;
    _debounce?.cancel();
  }

  void _onCameraMove(CameraPosition pos) {
    _center = pos.target;
  }

  void _onCameraIdle() {
    _isPinMoving.value = false;
    _debounce = Timer(const Duration(milliseconds: 500), () => _reverseGeocode(_center));
  }

  Future<void> _reverseGeocode(LatLng pos) async {
    _isGeocoding.value = true;
    final result = await _ctrl.reverseGeocode(pos.latitude, pos.longitude);
    _address.value = result;
    _isGeocoding.value = false;
  }

  // ── Current location ────────────────────────────────────────────────────────

  /// [silent] = true skips the permission rationale dialog (used on auto-open).
  Future<void> _goToMyLocation({bool silent = false}) async {
    if (_isLocating.value) return;
    _isLocating.value = true;

    try {
      // 1. Check permission status
      var status = await Permission.locationWhenInUse.status;

      if (status.isDenied) {
        // Show rationale dialog before asking (unless silent auto-open)
        if (!silent && mounted) {
          final shouldRequest = await _showPermissionDialog();
          if (!shouldRequest) {
            _isLocating.value = false;
            return;
          }
        }
        status = await Permission.locationWhenInUse.request();
      }

      if (status.isPermanentlyDenied) {
        if (mounted) _showOpenSettingsDialog();
        _isLocating.value = false;
        return;
      }

      if (!status.isGranted) {
        _isLocating.value = false;
        return;
      }

      // 2. Check service
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        if (mounted && !silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Please enable location services'),
              backgroundColor: Colors.orange.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
        _isLocating.value = false;
        return;
      }

      // 3. Get position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final latLng = LatLng(position.latitude, position.longitude);
      _center = latLng;

      // 4. Fly camera
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: latLng, zoom: _defaultZoom),
        ),
      );

      // 5. Reverse geocode the new position
      _reverseGeocode(latLng);
    } catch (e) {
      if (mounted && !silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get location: ${e.toString().split('\n').first}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      _isLocating.value = false;
    }
  }

  Future<bool> _showPermissionDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: background.value,
            title: Row(
              children: [
                Icon(Icons.location_on_rounded, color: primaryColor.value),
                const SizedBox(width: 8),
                Text(
                  'Location Access',
                  style: TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: darkGrey.value,
                  ),
                ),
              ],
            ),
            content: Text(
              'Allow the app to access your location to set your delivery address automatically.',
              style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: grey3.value),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Not now', style: TextStyle(color: grey2.value, fontFamily: 'Nunito Sans')),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor.value,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: const Text('Allow', style: TextStyle(color: Colors.white, fontFamily: 'Nunito Sans')),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showOpenSettingsDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: background.value,
        title: Row(
          children: [
            Icon(Icons.location_off_rounded, color: Colors.red.shade500),
            const SizedBox(width: 8),
            Text(
              'Permission Denied',
              style: TextStyle(
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: darkGrey.value,
              ),
            ),
          ],
        ),
        content: Text(
          'Location permission is permanently denied. Please enable it in app settings.',
          style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: grey3.value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: grey2.value, fontFamily: 'Nunito Sans')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor.value,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Open Settings', style: TextStyle(color: Colors.white, fontFamily: 'Nunito Sans')),
          ),
        ],
      ),
    );
  }

  // ── Confirm ─────────────────────────────────────────────────────────────────

  Future<void> _confirm() async {
    await _ctrl.setAddress(
      _address.value,
      lat: _center.latitude,
      lng: _center.longitude,
    );
    if (mounted) Navigator.of(context).pop();
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          backgroundColor: background.value,
          body: Stack(
            children: [
              // ── Google Map ────────────────────────────────────────────────
              GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(target: _center, zoom: _defaultZoom),
                onCameraMoveStarted: _onCameraMoveStarted,
                onCameraMove: _onCameraMove,
                onCameraIdle: _onCameraIdle,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: true,
              ),

              // ── Center pin ───────────────────────────────────────────────
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drop shadow for the pin
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      transform: Matrix4.translationValues(
                        0,
                        _isPinMoving.value ? -12 : 0,
                        0,
                      ),
                      child: Icon(
                        Icons.location_pin,
                        size: 48,
                        color: primaryColor.value,
                        shadows: [
                          Shadow(
                            color: primaryColor.value.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    // Shadow dot under pin
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _isPinMoving.value ? 12 : 8,
                      height: _isPinMoving.value ? 6 : 4,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Top app bar ──────────────────────────────────────────────
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        _MapCircleButton(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: darkGrey.value),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: background.value,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.location_on_rounded, color: primaryColor.value, size: 16),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Obx(() => Text(
                                        _isPinMoving.value ? 'Dragging...' : _address.value,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontFamily: 'Nunito Sans',
                                          fontWeight: FontWeight.w600,
                                          color: darkGrey.value,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── My Location FAB ──────────────────────────────────────────
              Positioned(
                right: 16,
                bottom: 172,
                child: Obx(() => _MapCircleButton(
                      onTap: _isLocating.value ? null : () => _goToMyLocation(),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _isLocating.value
                            ? SizedBox(
                                key: const ValueKey('loading'),
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation(primaryColor.value),
                                ),
                              )
                            : Icon(
                                key: const ValueKey('icon'),
                                Icons.my_location_rounded,
                                size: 22,
                                color: primaryColor.value,
                              ),
                      ),
                    )),
              ),

              // ── Bottom confirm panel ─────────────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: background.value,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, -4))],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Drag handle
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: grey2.value.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Label
                          Text(
                            'Selected Location',
                            style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value),
                          ),
                          const SizedBox(height: 6),

                          // Address row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: primaryColor.value.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.location_on_rounded, color: primaryColor.value, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Obx(() {
                                  if (_isGeocoding.value) {
                                    return Row(
                                      children: [
                                        SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation(grey2.value),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Finding address...',
                                          style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value),
                                        ),
                                      ],
                                    );
                                  }
                                  return Text(
                                    _address.value,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Nunito Sans',
                                      color: darkGrey.value,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  );
                                }),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // ── Use current location button ──────────────────
                          Obx(() => InkWell(
                                onTap: _isLocating.value ? null : () => _goToMyLocation(),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: primaryColor.value.withOpacity(0.07),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: primaryColor.value.withOpacity(0.2)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 250),
                                        child: _isLocating.value
                                            ? SizedBox(
                                                key: const ValueKey('spin'),
                                                width: 18,
                                                height: 18,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation(primaryColor.value),
                                                ),
                                              )
                                            : Icon(
                                                key: const ValueKey('loc'),
                                                Icons.my_location_rounded,
                                                size: 18,
                                                color: primaryColor.value,
                                              ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _isLocating.value ? 'Getting location...' : 'Use current location',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Nunito Sans',
                                          color: primaryColor.value,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )),

                          const SizedBox(height: 12),

                          // Confirm button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: Obx(() => ElevatedButton(
                                  onPressed: (_isGeocoding.value || _isPinMoving.value) ? null : _confirm,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor.value,
                                    disabledBackgroundColor: primaryColor.value.withOpacity(0.5),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Confirm Location',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'Nunito Sans',
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}

// ── Small helper widget: circular button for map overlay ─────────────────────

class _MapCircleButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  const _MapCircleButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: background.value,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8)],
        ),
        child: Center(child: child),
      ),
    );
  }
}

// ── Dark map style ────────────────────────────────────────────────────────────

const _darkMapStyle = '''[
  {"elementType":"geometry","stylers":[{"color":"#212121"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#212121"}]},
  {"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#757575"}]},
  {"featureType":"administrative.country","elementType":"labels.text.fill","stylers":[{"color":"#9e9e9e"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#bdbdbd"}]},
  {"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#181818"}]},
  {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},
  {"featureType":"poi.park","elementType":"labels.text.stroke","stylers":[{"color":"#1b1b1b"}]},
  {"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#2c2c2c"}]},
  {"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#8a8a8a"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#373737"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3c3c3c"}]},
  {"featureType":"road.highway.controlled_access","elementType":"geometry","stylers":[{"color":"#4e4e4e"}]},
  {"featureType":"road.local","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},
  {"featureType":"transit","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#000000"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#3d3d3d"}]}
]''';
