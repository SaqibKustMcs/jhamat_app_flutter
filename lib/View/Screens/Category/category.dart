import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Models/Category/category_model.dart';
import 'package:cloth_shop_flutter/Models/Product/product_model.dart';
import 'package:cloth_shop_flutter/Services/Api/category_api_service.dart';
import 'package:cloth_shop_flutter/Services/Api/product_api_service.dart';
import 'package:cloth_shop_flutter/View/Widgets/product_grid_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class Category extends StatefulWidget {
  final CategoryModel? category;
  const Category({super.key, this.category});

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  static const int _pageSize = 20;

  final _productApi = ProductApiService();
  final _categoryApi = CategoryApiService();
  final ScrollController _scroll = ScrollController();

  List<CategoryModel> _subCategories = [];
  List<ProductModel> _products = [];

  CategoryModel? _selectedSub;

  bool _loadingProducts = true;
  bool _loadingSubCategories = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _total = 0;
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadAll();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadSubCategories(), _loadProducts(reset: true)]);
  }

  Future<void> _loadSubCategories() async {
    if (widget.category?.id == null) {
      if (mounted) setState(() => _loadingSubCategories = false);
      return;
    }
    final subs = await _categoryApi.getAllCategories(
      type: 'PRODUCT_CATEGORY',
      shopCategoryId: widget.category!.id,
      status: 'ACTIVE',
    );
    if (mounted) setState(() { _subCategories = subs; _loadingSubCategories = false; });
  }

  Future<void> _loadProducts({required bool reset, CategoryModel? sub}) async {
    if (!mounted) return;
    if (reset) setState(() { _loadingProducts = true; _offset = 0; _products = []; });

    final result = await _productApi.getProductsByCategory(
      shopCategoryId: (sub ?? _selectedSub) == null ? widget.category?.id : null,
      productCategoryId: (sub ?? _selectedSub)?.id,
      limit: _pageSize,
      offset: 0,
    );

    if (!mounted) return;
    setState(() {
      _products = result.products;
      _total = result.total;
      _offset = result.products.length;
      _hasMore = _offset < _total;
      _loadingProducts = false;
    });
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);

    final result = await _productApi.getProductsByCategory(
      shopCategoryId: _selectedSub == null ? widget.category?.id : null,
      productCategoryId: _selectedSub?.id,
      limit: _pageSize,
      offset: _offset,
    );

    if (!mounted) return;
    setState(() {
      _products.addAll(result.products);
      _offset += result.products.length;
      _hasMore = _offset < _total;
      _isLoadingMore = false;
    });
  }

  void _selectSub(CategoryModel? sub) {
    if (_selectedSub?.id == sub?.id) return;
    setState(() => _selectedSub = sub);
    _loadProducts(reset: true, sub: sub);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  Text(
                    widget.category?.name ?? 'Category',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 20, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Sub-categories row ───────────────────────────────────────
            _buildSubCategoryRow(),
            const SizedBox(height: 16),

            // ── Product count header ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Text(
                    _selectedSub?.name ?? 'All Products',
                    style: TextStyle(fontSize: 16, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                  const Spacer(),
                  if (!_loadingProducts)
                    Text('$_total item${_total == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Product grid ─────────────────────────────────────────────
            Expanded(child: _buildProductGrid()),
          ],
        ),
      ),
    );
  }

  // ── Sub-category chips ──────────────────────────────────────────────────────

  Widget _buildSubCategoryRow() {
    if (_loadingSubCategories) {
      return SizedBox(
        height: 38,
        child: Skeletonizer(
          enabled: true,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, __) => Container(
              width: 80, height: 34,
              decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      );
    }
    if (_subCategories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 38,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        children: [
          _SubChip(label: 'All', selected: _selectedSub == null, onTap: () => _selectSub(null)),
          ..._subCategories.map(
            (sub) => _SubChip(label: sub.name, selected: _selectedSub?.id == sub.id, onTap: () => _selectSub(sub)),
          ),
        ],
      ),
    );
  }

  // ── Product grid ────────────────────────────────────────────────────────────

  Widget _buildProductGrid() {
    if (_loadingProducts) {
      return Skeletonizer(
        enabled: true,
        child: GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisExtent: 230, mainAxisSpacing: 12, crossAxisSpacing: 12,
          ),
          itemCount: 6,
          itemBuilder: (_, __) => Container(decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(6))),
        ),
      );
    }

    if (_products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 72, color: grey2.value.withOpacity(0.35)),
            const SizedBox(height: 16),
            Text('No products found',
                style: TextStyle(fontSize: 16, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value)),
            const SizedBox(height: 6),
            Text(_selectedSub != null ? 'Try selecting a different sub-category' : 'Check back later',
                style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
          ],
        ),
      );
    }

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, i) => RepaintBoundary(child: ProductGridCard(product: _products[i])),
              childCount: _products.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisExtent: 230, mainAxisSpacing: 12, crossAxisSpacing: 12,
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildLoadMoreFooter()),
      ],
    );
  }

  Widget _buildLoadMoreFooter() {
    if (_isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(primaryColor.value))),
      );
    }
    if (!_hasMore && _products.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('All $_total products loaded', style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value))),
      );
    }
    if (_hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: TextButton.icon(
            onPressed: _loadMore,
            style: TextButton.styleFrom(
              backgroundColor: lightGrey.value,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            icon: Icon(Icons.expand_more_rounded, size: 20, color: primaryColor.value),
            label: Text('Load More', style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: primaryColor.value)),
          ),
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}

// ── Sub-category chip ─────────────────────────────────────────────────────────

class _SubChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SubChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? primaryColor.value : lightGrey.value,
            borderRadius: BorderRadius.circular(20),
            border: selected ? null : Border.all(color: grey2.value.withOpacity(0.2)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13, fontFamily: 'Nunito Sans',
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? background.value : grey3.value,
            ),
          ),
        ),
      ),
    );
  }
}
