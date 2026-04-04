import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Banner/banner_controller.dart';
import 'package:cloth_shop_flutter/Models/Banner/banner_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Utility class — shows pending modal banners as full-screen overlays.
/// Cycles through all pending banners one by one (each dismissed individually).
class ModalBannerOverlay {
  const ModalBannerOverlay._();

  /// Call this from HomeScreen.initState (after first frame).
  static Future<void> showIfNeeded(BuildContext context) async {
    if (!Get.isRegistered<BannerController>()) return;
    final ctrl = Get.find<BannerController>();

    // Wait until modal banners are loaded
    int attempts = 0;
    while (ctrl.isLoadingModal.value && attempts < 20) {
      await Future.delayed(const Duration(milliseconds: 150));
      attempts++;
    }

    final pending = await ctrl.getPendingModalBanners();
    if (pending.isEmpty) return;

    // Show banners one by one
    for (final banner in pending) {
      await ctrl.markModalShown(banner);
      if (!context.mounted) break;
      await showDialog(
        context: context,
        barrierColor: Colors.black.withOpacity(0.75),
        barrierDismissible: true,
        builder: (_) => _ModalBannerDialog(banner: banner),
      );
    }
  }
}

class _ModalBannerDialog extends StatelessWidget {
  final BannerModel banner;
  const _ModalBannerDialog({required this.banner});

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Banner image / content ──────────────────────────────────────
          Container(
            width: screenW,
            constraints: BoxConstraints(maxHeight: screenH * 0.78),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: background.value,
            ),
            clipBehavior: Clip.hardEdge,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image
                if (banner.imageUrl.isNotEmpty)
                  Flexible(
                    child: CachedNetworkImage(
                      imageUrl: banner.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        height: 300,
                        color: lightGrey.value,
                        child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(primaryColor.value))),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        height: 200,
                        color: lightGrey.value,
                        child: Icon(Icons.image_outlined, size: 60, color: grey2.value),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [banner.gradientStart, banner.gradientEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(Icons.local_offer_rounded, size: 80, color: primaryColor.value.withOpacity(0.5)),
                    ),
                  ),

                // Text content
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (banner.discount.isNotEmpty) ...[
                        Row(
                          children: [
                            Text(
                              banner.discount,
                              style: TextStyle(fontSize: 36, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w900, color: primaryColor.value, height: 1.0),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'OFF',
                              style: TextStyle(fontSize: 22, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w700, color: darkGrey.value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      Text(
                        banner.title,
                        style: TextStyle(fontSize: 20, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w700, color: darkGrey.value),
                      ),
                      if (banner.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          banner.description,
                          style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: grey3.value, height: 1.5),
                        ),
                      ],
                      if (banner.buttonText.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _handleTap(banner);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor.value,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              banner.buttonText,
                              style: const TextStyle(fontSize: 15, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Close (×) button ────────────────────────────────────────────
          Positioned(
            top: -14,
            right: -14,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: const Icon(Icons.close_rounded, size: 20, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTap(BannerModel banner) {
    // Future: navigate based on banner.linkType + banner.linkId / linkUrl
  }
}
