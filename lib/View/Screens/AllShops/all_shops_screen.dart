import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Shop/shop_controller.dart';
import 'package:cloth_shop_flutter/Models/Shop/shop_model.dart';
import 'package:cloth_shop_flutter/View/Screens/ShopDetail/shopDetail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AllShopsScreen extends StatefulWidget {
  const AllShopsScreen({super.key});

  static void push() =>
      Get.to(() => const AllShopsScreen(), transition: Transition.rightToLeftWithFade);

  @override
  State<AllShopsScreen> createState() => _AllShopsScreenState();
}

class _AllShopsScreenState extends State<AllShopsScreen> {
  late final ShopController _shopCtrl;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _shopCtrl = Get.isRegistered<ShopController>()
        ? Get.find<ShopController>()
        : Get.put(ShopController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_shopCtrl.allShops.isEmpty) _shopCtrl.fetchAllShops();
    });
  }

  List<ShopModel> get _filtered {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _shopCtrl.allShops;
    return _shopCtrl.allShops
        .where((s) =>
            (s.shopName ?? '').toLowerCase().contains(q) ||
            (s.description ?? '').toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ── App bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  InkWell(
                    onTap: Get.back,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      height: 40, width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back, color: grey3.value),
                    ),
                  ),
                  const Spacer(),
                  Text('All Shops',
                      style: TextStyle(fontSize: 20, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value)),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Search bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                height: 46,
                decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(14)),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500, color: darkGrey.value),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Search shops…',
                    hintStyle: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: grey2.value),
                    prefixIcon: Icon(Icons.search_rounded, color: grey2.value, size: 20),
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Grid ────────────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (_shopCtrl.isLoading.value && _shopCtrl.allShops.isEmpty) {
                  return _buildSkeleton();
                }
                final shops = _filtered;
                if (shops.isEmpty) {
                  return _buildEmpty();
                }
                return RefreshIndicator(
                  color: primaryColor.value,
                  onRefresh: _shopCtrl.fetchAllShops,
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 200,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: shops.length,
                    itemBuilder: (_, i) => _ShopGridCard(shop: shops[i]),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Skeletonizer(
      enabled: true,
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisExtent: 200, crossAxisSpacing: 12, mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Container(decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(14))),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.storefront_outlined, size: 72, color: grey2.value.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            _search.trim().isEmpty ? 'No shops yet' : 'No results for "$_search"',
            style: TextStyle(fontSize: 16, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
          ),
        ],
      ),
    );
  }
}

// ── Shop grid card ────────────────────────────────────────────────────────────

class _ShopGridCard extends StatelessWidget {
  final ShopModel shop;
  const _ShopGridCard({required this.shop});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.to(() => ShopDetail(shop: shop), transition: Transition.rightToLeftWithFade),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: lightGrey.value,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover / profile image
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14)),
              child: _buildImage(),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            shop.shopName ?? 'Shop',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ),
                        if (shop.isVerified == true)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(Icons.verified_rounded, size: 14, color: primaryColor.value),
                          ),
                      ],
                    ),
                    if (shop.description != null && shop.description!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        shop.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, fontFamily: 'Nunito Sans', color: grey2.value),
                      ),
                    ],
                    const Spacer(),
                    Row(
                      children: [
                        Icon(Icons.people_alt_outlined, size: 12, color: grey2.value),
                        const SizedBox(width: 4),
                        Text(
                          '${shop.followers?.length ?? 0} followers',
                          style: TextStyle(fontSize: 11, fontFamily: 'Nunito Sans', color: grey2.value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final img = shop.coverImage?.isNotEmpty == true ? shop.coverImage : shop.profileImage;
    if (img != null && img.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: img,
        height: 110, width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(height: 110, color: lightGrey.value),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      height: 110, width: double.infinity,
      color: primaryColor.value.withOpacity(0.08),
      child: Center(child: Icon(Icons.storefront_rounded, size: 36, color: primaryColor.value.withOpacity(0.4))),
    );
  }
}
