import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Models/Product/product_model.dart';
import 'package:cloth_shop_flutter/Services/Api/product_api_service.dart';
import 'package:cloth_shop_flutter/View/Widgets/product_grid_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

enum AllProductsMode { featured, all }

class AllProductsScreen extends StatefulWidget {
  final String title;
  final AllProductsMode mode;

  const AllProductsScreen({
    super.key,
    this.title = 'All Products',
    this.mode = AllProductsMode.featured,
  });

  static void pushFeatured() => Get.to(
        () => const AllProductsScreen(title: 'Featured Products', mode: AllProductsMode.featured),
        transition: Transition.rightToLeftWithFade,
      );

  static void pushAll() => Get.to(
        () => const AllProductsScreen(title: 'All Products', mode: AllProductsMode.all),
        transition: Transition.rightToLeftWithFade,
      );

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  static const int _pageSize = 20;

  final _api = ProductApiService();
  final ScrollController _scroll = ScrollController();

  List<ProductModel> _products = [];
  bool _loading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _total = 0;
  int _offset = 0;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadPage(reset: true);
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

  Future<void> _loadPage({required bool reset}) async {
    if (reset) setState(() { _loading = true; _offset = 0; _products = []; });

    final result = await _fetchProducts(offset: 0);
    if (!mounted) return;
    setState(() {
      _products = result.products;
      _total = result.total;
      _offset = result.products.length;
      _hasMore = _offset < _total;
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    final result = await _fetchProducts(offset: _offset);
    if (!mounted) return;
    setState(() {
      _products.addAll(result.products);
      _offset += result.products.length;
      _hasMore = _offset < _total;
      _isLoadingMore = false;
    });
  }

  Future<PaginatedProducts> _fetchProducts({required int offset}) {
    if (widget.mode == AllProductsMode.featured) {
      return _api.getFeaturedProducts(limit: _pageSize, offset: offset);
    }
    return _api.searchProducts(_search, limit: _pageSize, offset: offset);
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
                  Text(widget.title,
                      style: TextStyle(fontSize: 20, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value)),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Search bar (only for "all" mode) ────────────────────────
            if (widget.mode == AllProductsMode.all) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(14)),
                  child: TextField(
                    onChanged: (v) {
                      setState(() => _search = v);
                      _loadPage(reset: true);
                    },
                    style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500, color: darkGrey.value),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search products…',
                      hintStyle: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: grey2.value),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(13),
                        child: SvgPicture.asset('assets/images/search.svg', height: 16, width: 16, color: grey2.value),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Count row ────────────────────────────────────────────────
            if (!_loading)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: Row(
                  children: [
                    Text('$_total product${_total == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value)),
                  ],
                ),
              ),

            // ── Grid ────────────────────────────────────────────────────
            Expanded(child: _buildGrid()),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid() {
    if (_loading) {
      return Skeletonizer(
        enabled: true,
        child: GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 300, mainAxisExtent: 225, crossAxisSpacing: 9, mainAxisSpacing: 9,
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
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: primaryColor.value,
      onRefresh: () => _loadPage(reset: true),
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (_, i) => RepaintBoundary(child: ProductGridCard(product: _products[i])),
                childCount: _products.length,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 300, mainAxisExtent: 225, crossAxisSpacing: 9, mainAxisSpacing: 9,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildFooter()),
        ],
      ),
    );
  }

  Widget _buildFooter() {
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
