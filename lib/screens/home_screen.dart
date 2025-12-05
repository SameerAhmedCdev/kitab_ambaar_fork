import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kitab_ambaar/screens/search_screen.dart';
import '../Services/woo_service.dart';
import '../widgets/product_card.dart';
import 'archive_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WooService _service = WooService();
  final Map<String, int> _categoryIds = {};

  Future<List<Product>>? _latestFuture;
  Future<List<Product>>? _booksFuture;
  Future<List<Product>>? _magazinesFuture;
  Future<List<Product>>? _journalsFuture;
  Future<List<Product>>? _periodicalsFuture;
  Future<List<Product>>? _dictionariesFuture;

  List<Category> _topCategories = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initHome();
  }

  Future<void> _initHome() async {
    try {
      final cats = await _service.fetchCategories();

      for (var c in cats) {
        _categoryIds[c.slug] = c.id;
      }

      final allowedSlugs = [
        'books',
        'journals-annual',
        'magazines-monthly',
        'periodicals',
        'dictionary',
      ];

      _topCategories = cats
          .where((c) => allowedSlugs.contains(c.slug))
          .toList();

      _latestFuture = _safeFetchProducts();
      _booksFuture = _fetchBySlug('books');
      _magazinesFuture = _fetchBySlug('magazines-monthly');
      _journalsFuture = _fetchBySlug('journals-annual');
      _periodicalsFuture = _fetchBySlug('periodicals');
      _dictionariesFuture = _fetchBySlug('dictionary');

      if (mounted) {
        setState(() => _loading = false);
      }
    } on SocketException {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Check your internet connection')),
        );
      }
    } catch (_) {
      // Leave unwanted errors unhandled
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<List<Product>> _safeFetchProducts({int? categoryId}) async {
    try {
      return await _service.fetchProducts(categoryId: categoryId, perPage: 12);
    } catch (e) {
      debugPrint('Error fetching products: $e');
      return [];
    }
  }

  Future<List<Product>> _fetchBySlug(String slug) async {
    try {
      if (_categoryIds.containsKey(slug)) {
        return await _safeFetchProducts(categoryId: _categoryIds[slug]);
      }
    } catch (e) {
      debugPrint('Error fetching slug $slug: $e');
    }
    return [];
  }

  void _openArchive(int? catId, String title) {
    if (catId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ArchiveScreen(initialCategoryId: catId, initialTitle: title),
      ),
    );
  }

  Widget _sectionHeader(String title, int? catId) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF004D40),
                ),
              ),
            ),
            if (catId != null)
              GestureDetector(
                onTap: () => _openArchive(catId, title),
                child: const Text(
                  "See all →",
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _horizontalList(Future<List<Product>>? future) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 260,
        child: future == null
            ? const Center(child: CircularProgressIndicator())
            : FutureBuilder<List<Product>>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No products found'));
                  }

                  final items = snapshot.data!;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemBuilder: (_, i) => SizedBox(
                      width: 150,
                      child: ProductCard(product: items[i]),
                    ),
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemCount: items.length,
                  );
                },
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: Colors.white,
        backgroundColor: Colors.teal,
        onRefresh: () async {
          setState(() {
            _latestFuture = null;
            _booksFuture = null;
            _magazinesFuture = null;
            _journalsFuture = null;
            _periodicalsFuture = null;
            _dictionariesFuture = null;
            _loading = true;
          });
          await _initHome();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Collapsing AppBar with Logo + Search
            SliverAppBar(
              backgroundColor: Colors.teal,
              pinned: true,
              expandedHeight: 220,
              toolbarHeight: 100,
              elevation: 8,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/images/1.png', height: 65),
                  IconButton(
                    icon: const Icon(
                      Icons.search,
                      size: 28,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    ),
                  ),
                ],
              ),
              flexibleSpace: LayoutBuilder(
                builder: (context, constraints) {
                  bool collapsed = constraints.maxHeight <= kToolbarHeight + 20;
                  return FlexibleSpaceBar(
                    background: Column(
                      children: [
                        const SizedBox(height: 120),
                        if (!collapsed)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 10,
                            ),
                            child: Text(
                              'As the first Balochi digital archive, Kitabambaar offers a vast collection of books, magazines, periodicals, and journals for readers and researchers.',
                              textAlign: TextAlign.justify,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Top categories
            if (!_loading)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 60,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _topCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () => _openArchive(
                        _topCategories[i].id,
                        _topCategories[i].name,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Center(
                          child: Text(
                            _topCategories[i].name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 23)),
            _sectionHeader('Latest Uploads', null),
            _horizontalList(_latestFuture),
            const SliverToBoxAdapter(child: SizedBox(height: 23)),
            _sectionHeader('Books', _categoryIds['books']),
            _horizontalList(_booksFuture),
            const SliverToBoxAdapter(child: SizedBox(height: 23)),
            _sectionHeader('Magazines', _categoryIds['magazines-monthly']),
            _horizontalList(_magazinesFuture),
            const SliverToBoxAdapter(child: SizedBox(height: 23)),
            _sectionHeader('Dictionaries', _categoryIds['dictionary']),
            _horizontalList(_dictionariesFuture),
            const SliverToBoxAdapter(child: SizedBox(height: 23)),
            _sectionHeader('Periodicals', _categoryIds['periodicals']),
            _horizontalList(_periodicalsFuture),
            const SliverToBoxAdapter(child: SizedBox(height: 23)),
            _sectionHeader('Annual Journals', _categoryIds['journals-annual']),
            _horizontalList(_journalsFuture),
            const SliverToBoxAdapter(child: SizedBox(height: 130)),
          ],
        ),
      ),
    );
  }
}
