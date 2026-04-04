import 'dart:async';

import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Models/Product/product_model.dart';
import 'package:cloth_shop_flutter/Services/Api/product_api_service.dart';
import 'package:cloth_shop_flutter/View/Widgets/product_grid_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static void push() =>
      Get.to(() => const SearchScreen(), transition: Transition.fadeIn);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const int _pageSize = 20;

  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final ProductApiService _api = ProductApiService();

  Timer? _debounce;
  List<ProductModel> _results = [];
  bool _loading = true;
  bool _isSearching = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _total = 0;
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.requestFocus();
      _loadPage(reset: true);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadPage({required bool reset}) async {
    if (reset) {
      setState(() { _loading = true; _offset = 0; _results = []; });
    }
    final result = await _api.searchProducts(_ctrl.text.trim(), limit: _pageSize, offset: 0);
    if (!mounted) return;
    setState(() {
      _results = result.products;
      _total = result.total;
      _offset = result.products.length;
      _hasMore = _offset < _total;
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    final result = await _api.searchProducts(_ctrl.text.trim(), limit: _pageSize, offset: _offset);
    if (!mounted) return;
    setState(() {
      _results.addAll(result.products);
      _offset += result.products.length;
      _hasMore = _offset < _total;
      _isLoadingMore = false;
    });
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      await _loadPage(reset: true);
      if (mounted) setState(() => _isSearching = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ── Search bar ──────────────────────────────────────────────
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
                      child: Icon(Icons.arrow_back, color: grey3.value, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(14)),
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        onChanged: _onChanged,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (v) { _debounce?.cancel(); _loadPage(reset: true); },
                        style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search products…',
                          hintStyle: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: grey2.value),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(13),
                            child: SvgPicture.asset('assets/images/search.svg', height: 16, width: 16, color: grey2.value),
                          ),
                          suffixIcon: _ctrl.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.close_rounded, size: 18, color: grey2.value),
                                  onPressed: () {
                                    _ctrl.clear();
                                    _onChanged('');
                                    _focus.requestFocus();
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Result count / searching indicator ─────────────────────
            if (!_loading)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Row(
                  children: [
                    if (_isSearching)
                      Row(children: [
                        SizedBox(width: 12, height: 12,
                          child: CircularProgressIndicator(strokeWidth: 1.5, valueColor: AlwaysStoppedAnimation(primaryColor.value))),
                        const SizedBox(width: 8),
                        Text('Searching…', style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value)),
                      ])
                    else
                      Text(
                        _ctrl.text.trim().isEmpty
                            ? '$_total products'
                            : '$_total results for "${_ctrl.text.trim()}"',
                        style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 10),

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

    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 72, color: grey2.value.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text(
              _ctrl.text.trim().isEmpty ? 'No products found' : 'No results for "${_ctrl.text.trim()}"',
              style: TextStyle(fontSize: 15, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
            ),
            if (_ctrl.text.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Try a different keyword', style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
            ],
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
              (_, i) => RepaintBoundary(child: ProductGridCard(product: _results[i])),
              childCount: _results.length,
            ),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300, mainAxisExtent: 225, crossAxisSpacing: 9, mainAxisSpacing: 9,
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
    if (!_hasMore && _results.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('All ${_total} products loaded', style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value))),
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
