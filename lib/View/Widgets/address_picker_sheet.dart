import 'dart:async';

import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Address/delivery_address_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/MapPicker/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressPickerSheet extends StatefulWidget {
  const AddressPickerSheet({super.key});

  static Future<void> show(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddressPickerSheet(),
    );
    // Sheet is now closed — safe to use parent context for map navigation
    if (result == 'map' && context.mounted) {
      await MapPickerScreen.push(context);
    }
  }

  @override
  State<AddressPickerSheet> createState() => _AddressPickerSheetState();
}

class _AddressPickerSheetState extends State<AddressPickerSheet> {
  final DeliveryAddressController _ctrl = Get.find<DeliveryAddressController>();
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _ctrl.clearSuggestions();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {}); // Refresh suffix icon
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _ctrl.searchPlaces(value);
    });
  }

  Future<void> _useCurrentLocation() async {
    final ok = await _ctrl.getCurrentLocation();
    if (ok && mounted) Navigator.of(context).pop();
  }

  void _openMapPicker() {
    // Return 'map' so show() can navigate from the valid parent context
    Navigator.of(context).pop('map');
  }

  Future<void> _selectPlace(PlaceSuggestion place) async {
    await _ctrl.selectPlace(place);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Obx(() {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.only(bottom: bottomInset),
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: grey2.value.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // ── Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(Icons.location_on_rounded, color: primaryColor.value, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Set Delivery Address',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Nunito Sans',
                        color: darkGrey.value,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Search field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: lightGrey.value,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: grey2.value.withOpacity(0.15)),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    autofocus: false,
                    onChanged: _onSearchChanged,
                    style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: darkGrey.value),
                    decoration: InputDecoration(
                      hintText: 'Search address...',
                      hintStyle: TextStyle(color: grey2.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                      prefixIcon: Icon(Icons.search_rounded, color: grey2.value, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close_rounded, color: grey2.value, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                _ctrl.clearSuggestions();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Action buttons row (current location + pick on map)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    // Use current location
                    Expanded(
                      child: _ActionTile(
                        icon: _ctrl.isLoadingLocation.value
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(primaryColor.value),
                                ),
                              )
                            : Icon(Icons.my_location_rounded, color: primaryColor.value, size: 20),
                        label: _ctrl.isLoadingLocation.value ? 'Locating...' : 'Current location',
                        onTap: _ctrl.isLoadingLocation.value ? null : _useCurrentLocation,
                        color: primaryColor.value,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Pick on map
                    Expanded(
                      child: _ActionTile(
                        icon: Icon(Icons.map_outlined, color: Colors.teal.shade600, size: 20),
                        label: 'Pick on map',
                        onTap: _openMapPicker,
                        color: Colors.teal.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Suggestions
              if (_ctrl.isLoadingSuggestions.value)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(primaryColor.value),
                  ),
                )
              else if (_ctrl.suggestions.isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.32),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shrinkWrap: true,
                    itemCount: _ctrl.suggestions.length,
                    separatorBuilder: (_, __) => Divider(color: grey2.value.withOpacity(0.12), height: 1),
                    itemBuilder: (_, i) {
                      final place = _ctrl.suggestions[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                          child: Icon(Icons.location_on_outlined, color: grey3.value, size: 18),
                        ),
                        title: Text(
                          place.mainText,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Nunito Sans',
                            color: darkGrey.value,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: place.secondaryText.isNotEmpty
                            ? Text(
                                place.secondaryText,
                                style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        onTap: () => _selectPlace(place),
                      );
                    },
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Type to search or pick on map',
                    style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value),
                  ),
                ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    });
  }
}

// ── Small action tile button ─────────────────────────────────────────────────

class _ActionTile extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  const _ActionTile({required this.icon, required this.label, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Nunito Sans',
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
