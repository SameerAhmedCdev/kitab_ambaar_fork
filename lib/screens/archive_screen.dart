import 'package:flutter/material.dart';
import '../Services/woo_service.dart';
import '../widgets/category_button.dart';
import '../widgets/product_card.dart';
import 'webview_screen.dart';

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
  bool _isLoading = false;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _currentCategoryId = widget.initialCategoryId;
    _currentTitle = widget.initialTitle;
    _loadCategoriesAndProducts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isLoading &&
          _hasMore) {
        _loadMoreProducts();
      }
    });
  }

  Future<void> _loadCategoriesAndProducts() async {
    try {
      final cats = await _service.fetchCategories();
      setState(() {
        _categories = cats;
      });
      await _loadProducts(reset: true);
    } catch (e) {
      setState(() {
        _categories = [];
        _products = [];
      });
    }
  }

  Future<void> _loadProducts({bool reset = false}) async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      if (reset) {
        _currentPage = 1;
        _products.clear();
        _hasMore = true;
      }

      final newProducts = await _service.fetchProducts(
        categoryId: _currentCategoryId,
        perPage: 20,
        page: _currentPage,
      );

      setState(() {
        if (newProducts.isEmpty) {
          _hasMore = false;
        } else {
          _currentPage++;
          _products.addAll(newProducts);
        }
      });
    } catch (e) {
      debugPrint("Error loading products: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreProducts() async {
    await _loadProducts();
  }

  void _switchCategory(Category cat) {
    setState(() {
      _currentCategoryId = cat.id;
      _currentTitle = cat.name;
      _hasMore = true;
    });
    _loadProducts(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_currentTitle)),
      body: Column(
        children: [
          // 🔹 Category Bar
          SizedBox(
            height: 68,
            child: _categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: _categories.map((cat) {
                  final isActive = cat.id == _currentCategoryId;
                  return CategoryButton(
                    label: cat.name,
                    isActive: isActive,
                    onTap: () => _switchCategory(cat),
                  );
                }).toList(),
              ),
            ),
          ),

          // 🔹 Products Grid
          Expanded(
            child: _products.isEmpty && !_isLoading
                ? const Center(child: Text("No products found"))
                : GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _products.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _products.length) {
                  // Loading indicator at the end
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final p = _products[index];
                return GestureDetector(
                  onTap: p.pdfUrl != null
                      ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WebViewScreen(
                          url: p.pdfUrl!,
                          title: p.name,
                        ),
                      ),
                    );
                  }
                      : null,
                  child: ProductCard(product: p),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
