import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Constants/api_constants.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Category/category_controller.dart';
import 'package:cloth_shop_flutter/Models/Category/category_model.dart';
import 'package:cloth_shop_flutter/View/Screens/Category/category.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Circle image size in the category grid (fixed width × height).
const double _kCategoryGridImageSize = 85;

String? _resolvedCategoryIconUrl(String? icon) {
  if (icon == null || icon.trim().isEmpty) return null;
  final s = icon.trim();
  if (s.startsWith('http://') || s.startsWith('https://')) return s;
  final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/$'), '');
  if (s.startsWith('/')) return '$base$s';
  return '$base/$s';
}

bool _isCategoryIconImage(String? icon) {
  if (icon == null || icon.trim().isEmpty) return false;
  final s = icon.trim();
  if (s.startsWith('http://') || s.startsWith('https://')) return true;
  if (s.startsWith('/') || s.toLowerCase().startsWith('uploads/')) return true;
  return RegExp(r'\.(png|jpe?g|gif|webp|svg)(\?.*)?$', caseSensitive: false).hasMatch(s);
}

class AllCategories extends StatefulWidget {
  final bool backIcon;
  const AllCategories({super.key, this.backIcon = false});

  @override
  State<AllCategories> createState() => _AllCategoriesState();
}

class _AllCategoriesState extends State<AllCategories> {
  late final CategoryController _ctrl;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _ctrl = Get.isRegistered<CategoryController>()
        ? Get.find<CategoryController>()
        : Get.put(CategoryController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ctrl.fetchShopCategories();
    });
  }

  List<CategoryModel> get _filtered {
    final list = _ctrl.shopCategories;
    if (_search.trim().isEmpty) return list;
    final q = _search.trim().toLowerCase();
    return list.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // ── App bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  widget.backIcon
                      ? InkWell(
                          onTap: Get.back,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: lightGrey.value,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.arrow_back, color: grey3.value),
                          ),
                        )
                      : const SizedBox(width: 40),
                  const Spacer(),
                  Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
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
                decoration: BoxDecoration(
                  color: lightGrey.value,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w500,
                    color: darkGrey.value,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Search categories…',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Nunito Sans',
                      color: grey2.value,
                    ),
                    prefixIcon: Icon(Icons.search_rounded, color: grey2.value, size: 20),
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Grid ────────────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                final loading = _ctrl.isLoading.value;

                if (loading && _ctrl.shopCategories.isEmpty) {
                  return _buildSkeleton();
                }

                final categories = _filtered;

                if (categories.isEmpty) {
                  return _buildEmpty();
                }

                return RefreshIndicator(
                  color: primaryColor.value,
                  onRefresh: _ctrl.fetchShopCategories,
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisExtent: 132,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (_, i) => _CategoryCard(category: categories[i]),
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
          crossAxisCount: 3,
          mainAxisExtent: 132,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Column(
          children: [
            Container(
              height: _kCategoryGridImageSize,
              width: _kCategoryGridImageSize,
              decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
            ),
            const SizedBox(height: 8),
            Container(height: 12, width: 70, color: lightGrey.value),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 72, color: grey2.value.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            _search.trim().isEmpty ? 'No categories yet' : 'No results for "$_search"',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w600,
              color: darkGrey.value,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category card ─────────────────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  const _CategoryCard({required this.category});

  bool get _isEmoji {
    final s = category.icon ?? '';
    return s.isNotEmpty && !_isCategoryIconImage(category.icon);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          Get.to(() => Category(category: category), transition: Transition.rightToLeftWithFade),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: _kCategoryGridImageSize,
            height: _kCategoryGridImageSize,
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
              child: _buildIcon(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
              color: darkGrey.value,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    if (_isCategoryIconImage(category.icon)) {
      final url = _resolvedCategoryIconUrl(category.icon);
      if (url == null) return _defaultIcon();
      return ClipOval(
        child: SizedBox(
          width: _kCategoryGridImageSize,
          height: _kCategoryGridImageSize,
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            width: _kCategoryGridImageSize,
            height: _kCategoryGridImageSize,
            placeholder: (_, __) => Container(color: lightGrey.value),
            errorWidget: (_, __, ___) => _defaultIcon(),
          ),
        ),
      );
    }
    if (_isEmoji) {
      return Center(child: Text(category.icon!, style: const TextStyle(fontSize: 34)));
    }
    return _defaultIcon();
  }

  Widget _defaultIcon() {
    return Center(
      child: Icon(Icons.storefront_rounded, size: 36, color: primaryColor.value.withOpacity(0.6)),
    );
  }
}
