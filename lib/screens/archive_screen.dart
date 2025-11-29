import 'dart:async';
import 'package:flutter/material.dart';
import 'package:kitab_ambaar/screens/product_detail_screen.dart';
import '../Services/woo_service.dart';
import '../widgets/category_button.dart';
import '../widgets/product_card.dart';

class ArchiveScreen extends StatefulWidget {
  final int initialCategoryId;
  final String initialTitle;

  const ArchiveScreen({
    super.key,
    required this.initialCategoryId,
    required this.initialTitle,
  });

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final WooService _service = WooService();

  List<Category> _categories = [];
  List<Product> _products = [];
  late int _currentCategoryId;
  late String _currentTitle;

  int _currentPage = 1;
  final int _perPage = 20;

  bool _isLoading = false; 
  bool _isInitialLoading = true;
  bool _hasMore = true;
  String? _errorMessage;

  final ScrollController _scrollController = ScrollController();
  Timer? _scrollDebounceTimer;

  @override
  void initState() {
    super.initState();
    _currentCategoryId = widget.initialCategoryId;
    _currentTitle = widget.initialTitle;
    _attachScrollListener();
    _loadCategoriesAndProducts();
  }

  void _attachScrollListener() {
    _scrollController.addListener(() {
      if (_isLoading || !_hasMore) return;

      final threshold = 200.0;
      final position = _scrollController.position;
      if (position.pixels >= position.maxScrollExtent - threshold) {
        _scrollDebounceTimer?.cancel();
        _scrollDebounceTimer = Timer(const Duration(milliseconds: 300), () {
          if (!_isLoading && _hasMore && mounted) {
            _loadMoreProducts();
          }
        });
      }
    });
  }

  Future<void> _loadCategoriesAndProducts() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
    });

    try {
      final cats = await _service.fetchCategories() ?? [];
      if (!mounted) return;
      setState(() => _categories = cats);

      await _loadProducts(reset: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _categories = [];
        _products = [];
        _errorMessage = "Failed to load categories or products.";
      });
    } finally {
      if (!mounted) return;
      setState(() => _isInitialLoading = false);
    }
  }

  Future<void> _loadProducts({bool reset = false}) async {
    if (_isLoading) return;

    if (reset) {
      _currentPage = 1;
      _hasMore = true;
      _products.clear();
      _errorMessage = null;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final newProducts = await _service.fetchProducts(
        categoryId: _currentCategoryId,
        perPage: _perPage,
        page: _currentPage,
      ) ?? [];

      if (!mounted) return;

      final fetchedCount = newProducts.length;
      setState(() {
        if (fetchedCount == 0 && _currentPage == 1) {
          _hasMore = false;
          _products = [];
        } else {
          _products.addAll(newProducts);
          _hasMore = fetchedCount >= _perPage;
          if (_hasMore) _currentPage++;
        }
      });
    } catch (e, st) {
      debugPrint('Error loading products: $e\n$st');
      if (!mounted) return;
      setState(() {
        _errorMessage = "Failed to load products. Tap to retry.";
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreProducts() async {
    if (!_hasMore || _isLoading) return;
    try {
      await _loadProducts(reset: false);
    } catch (_) {}
  }

  Future<void> _onRefresh() async {
    _currentPage = 1;
    _hasMore = true;
    _products.clear();
    await _loadCategoriesAndProducts();
  }

  void _switchCategory(Category cat) {
    if (cat.id == _currentCategoryId) return;
    setState(() {
      _currentCategoryId = cat.id;
      _currentTitle = cat.name;
      _hasMore = true;
      _currentPage = 1;
      _products.clear();
      _errorMessage = null;
      _isInitialLoading = true;
    });

    _loadProducts(reset: true).whenComplete(() {
      if (!mounted) return;
      setState(() => _isInitialLoading = false);
    });
  }

  @override
  void dispose() {
    _scrollDebounceTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildCategoryBar() {
    if (_categories.isEmpty) {
      return const SizedBox(
        height: 68,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SizedBox(
      height: 68,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: _categories.map((cat) {
            final isActive = cat.id == _currentCategoryId;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: CategoryButton(
                label: cat.name,
                isActive: isActive,
                onTap: () => _switchCategory(cat),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Expanded(
      child: _isInitialLoading && _products.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && _products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!,
                          style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () async {
                          setState(() {
                            _isInitialLoading = true;
                            _errorMessage = null;
                            _products.clear();
                            _currentPage = 1;
                            _hasMore = true;
                          });
                          try {
                            await _loadProducts(reset: true);
                          } catch (_) {}
                          if (!mounted) return;
                          setState(() => _isInitialLoading = false);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _products.isEmpty
                  ? const Center(child: Text("No products found"))
                  : RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: LayoutBuilder(builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        int crossAxisCount = 2;
                        if (width >= 1200) crossAxisCount = 5;
                        else if (width >= 900) crossAxisCount = 4;
                        else if (width >= 650) crossAxisCount = 3;

                        return GridView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: 0.68,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _products.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _products.length) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            final p = _products[index];

                            return GestureDetector(
                              onTap: (p.pdfUrl != null && p.pdfUrl!.isNotEmpty)
                                  ? () {
                                      try {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ProductDetailScreen(product: p),
                                          ),
                                        );
                                      } catch (_) {}
                                    }
                                  : null,
                              child: ProductCard(product: p),
                            );
                          },
                        );
                      }),
                    ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          _currentTitle,
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.withOpacity(0.8),
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        ),
      ),
      body: Column(
        children: [
          _buildCategoryBar(),
          _buildBody(),
        ],
      ),
    );
  }
}
