import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Banner/banner_controller.dart';
import 'package:cloth_shop_flutter/Models/Banner/banner_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PromotionalCarousel extends StatefulWidget {
  const PromotionalCarousel({super.key});

  @override
  State<PromotionalCarousel> createState() => _PromotionalCarouselState();
}

class _PromotionalCarouselState extends State<PromotionalCarousel> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController = CarouselSliderController();
  late final BannerController _bannerController;

  @override
  void initState() {
    super.initState();
    _bannerController = Get.isRegistered<BannerController>()
        ? Get.find<BannerController>()
        : Get.put(BannerController());
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = _bannerController.isLoadingCarousel.value;
      final banners = _bannerController.carouselBanners;

      // Loading skeleton
      if (loading && banners.isEmpty) {
        return Skeletonizer(
          enabled: true,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: lightGrey.value,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }

      // No banners from API — take zero space
      if (banners.isEmpty) return const SizedBox.shrink();

      // Clamp index when list shrinks
      if (_currentIndex >= banners.length) _currentIndex = 0;

      final hasMultipleBanners = banners.length > 1;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CarouselSlider.builder(
            carouselController: _carouselController,
            itemCount: banners.length,
            options: CarouselOptions(
              height: 180,
              viewportFraction: 1.0,
              autoPlay: hasMultipleBanners,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
              enableInfiniteScroll: hasMultipleBanners,
              scrollPhysics: hasMultipleBanners
                  ? null
                  : const NeverScrollableScrollPhysics(),
              onPageChanged: (index, _) => setState(() => _currentIndex = index),
            ),
            itemBuilder: (_, index, __) => _BannerCard(banner: banners[index]),
          ),
          if (hasMultipleBanners) ...[
            const SizedBox(height: 12),
            _DotsIndicator(
              count: banners.length,
              current: _currentIndex,
              onTap: (i) => _carouselController.animateToPage(i),
            ),
          ],
        ],
      );
    });
  }
}

// ── Single carousel card ──────────────────────────────────────────────────────

class _BannerCard extends StatelessWidget {
  final BannerModel banner;
  const _BannerCard({required this.banner});

  @override
  Widget build(BuildContext context) {
    final hasNetworkImage = banner.imageUrl.isNotEmpty;

    return GestureDetector(
      onTap: () => _handleTap(),
      child: Container(
        // height: 160,
        // width: double.infinity,
        // clipBehavior: Clip.hardEdge,
        // decoration: BoxDecoration(
        //   gradient: LinearGradient(
        //     colors: [banner.gradientStart, banner.gradientEnd],
        //     begin: Alignment.topLeft,
        //     end: Alignment.bottomRight,
        //   ),
        //   borderRadius: BorderRadius.circular(12),
        //   boxShadow: [
        //     BoxShadow(
        //       color: Colors.black.withOpacity(0.08),
        //       blurRadius: 10,
        //       // offset: const Offset(0, 4),
        //     ),
        //   ],
        // ),
        child: Stack(
          children: [
            // Background SVG pattern
            Container(
              height: 160,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: hasNetworkImage
                    ? CachedNetworkImage(
                        imageUrl: banner.imageUrl,
                        width: double.infinity,
                        height: 160,

                        fit: BoxFit.cover,
                        placeholder: (_, __) => const SizedBox(),
                        errorWidget: (_, __, ___) => Image.asset(
                          'assets/images/watch 1.png',
                          height: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      )
                    : SvgPicture.asset(
                        height: 160,
                        'assets/images/cardbackpic.svg',
                        color: primaryColor.value.withOpacity(0.2),
                      ),
              ),
            ),

            // Left text content
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (banner.title.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: primaryColor.value.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          banner.title,
                          style: TextStyle(
                            fontSize: 8,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    if (banner.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        banner.subtitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                    if (banner.discount.isNotEmpty)
                      Row(
                        children: [
                          Text(
                            banner.discount,
                            style: TextStyle(
                              fontSize: 24,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w900,
                              color: primaryColor.value,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            ' OFF',
                            style: TextStyle(
                              fontSize: 26,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    if (banner.description.isNotEmpty)
                      Text(
                        banner.description,
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (banner.buttonText.isNotEmpty)
                      Container(
                        height: 26,
                        width: 100,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: primaryColor.value,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.value.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            banner.buttonText,
                            style: const TextStyle(
                              fontSize: 9,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Right product image
            // Positioned(
            //   right: -10,
            //   top: 0,
            //   bottom: 0,
            //   child: SizedBox(
            //     width: 160,
            //     child: Center(
            //       child: hasNetworkImage
            //           ? CachedNetworkImage(
            //               imageUrl: banner.imageUrl,
            //               height: 160,
            //               width: 160,
            //               fit: BoxFit.contain,
            //               placeholder: (_, __) => const SizedBox(),
            //               errorWidget: (_, __, ___) => Image.asset(
            //                 'assets/images/watch 1.png',
            //                 height: 160,
            //                 fit: BoxFit.contain,
            //               ),
            //             )
            //           : Image.asset('assets/images/watch 1.png', height: 160, fit: BoxFit.contain),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  void _handleTap() {
    // Future: navigate based on banner.linkType + banner.linkId
  }
}

// ── Dots indicator ────────────────────────────────────────────────────────────

class _DotsIndicator extends StatelessWidget {
  final int count, current;
  final ValueChanged<int> onTap;
  const _DotsIndicator({required this.count, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (i) => GestureDetector(
          onTap: () => onTap(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 8,
            width: current == i ? 24 : 8,
            decoration: BoxDecoration(
              color: current == i ? primaryColor.value : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}
