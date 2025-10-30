// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:kitab_ambaar/screens/search_screen.dart';
import '../Services/woo_service.dart';
import '../widgets/product_card.dart';
import 'archive_screen.dart';
import '../models/models.dart';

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
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _initHome();
  }

  Future<void> _initHome() async {
    try {
      final cats = await _service.fetchCategories();
      for (var c in cats) {
        if (c.slug != null) {
          _categoryIds[c.slug] = c.id;
        }
      }

      final allowedSlugs = [
        'books',
        'journals-annual',
        'magazines-monthly',
        'periodicals',
        'dictionary',
      ];
      _topCategories = cats.where((c) => allowedSlugs.contains(c.slug)).toList();

      _latestFuture = _service.fetchProducts(perPage: 12);
      _booksFuture = _categoryIds.containsKey('books')
          ? _service.fetchProducts(categoryId: _categoryIds['books'], perPage: 12)
          : Future.value([]);
      _magazinesFuture = _categoryIds.containsKey('magazines-monthly')
          ? _service.fetchProducts(categoryId: _categoryIds['magazines-monthly'], perPage: 12)
          : Future.value([]);
      _journalsFuture = _categoryIds.containsKey('journals-annual')
          ? _service.fetchProducts(categoryId: _categoryIds['journals-annual'], perPage: 12)
          : Future.value([]);
      _periodicalsFuture = _categoryIds.containsKey('periodicals')
          ? _service.fetchProducts(categoryId: _categoryIds['periodicals'], perPage: 12)
          : Future.value([]);
      _dictionariesFuture = _categoryIds.containsKey('dictionary')
          ? _service.fetchProducts(categoryId: _categoryIds['dictionary'], perPage: 12)
          : Future.value([]);

      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMsg = e.toString();
      });
    }
  }

  void _openArchiveById(int? categoryId, String title) {
    if (categoryId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArchiveScreen(initialCategoryId: categoryId, initialTitle: title),
      ),
    );
  }

  Widget _sectionHeader(String title, int? catId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w700))),
          if (catId != null)
            GestureDetector(
              onTap: () => _openArchiveById(catId, title),
              child: const Text("See all →",
                  style:
                  TextStyle(color: Colors.blue, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
    );
  }

  Widget _buildHorizontalList(Future<List<Product>>? future, {double height = 230}) {
    return SizedBox(
      height: height,
      child: FutureBuilder<List<Product>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || (snapshot.data?.isEmpty ?? true)) {
            return const Center(child: Text('No items found'));
          }

          final items = snapshot.data!;
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (context, index) =>
                SizedBox(width: 150, child: ProductCard(product: items[index])),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: items.length,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMsg.isNotEmpty) {
      return Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              // ✅ Same styled header even on error
              Container(
                width: double.infinity,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.teal, Colors.teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Image.asset(
                            'lib/assets/images/1.png',
                            height: 80,
                          ),
                          Icon(Icons.error_outline, color: Colors.white, size: 32),
                        ],
                      ),
                      const SizedBox(height: 20),

                    ],
                  ),
                ),
              ),

              const SizedBox(height: 120),

              Image.asset(
                'lib/assets/images/error.png',
                height: 180,
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Something went wrong...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _errorMsg = '';
                    _initHome();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(140, 60), // ✅ fixed size
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16), // ✅ smoother corners
                  ),
                  elevation: 3, // ✅ premium soft shadow
                ),
                child: const Text(
                  "Retry",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18, // ✅ better readability
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),


              const SizedBox(height: 40),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body:

      Container(decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Colors.white,
            Colors.teal.shade200,
            Colors.teal.shade200,
            Colors.white,
          ],
        ),),
        child: RefreshIndicator(
          color: Colors.white,
          backgroundColor: Colors.teal,
          onRefresh: () async {
            setState(() => _loading = true);
            await _initHome(); // ✅ reload the data
          },
          child:

        SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Premium Gradient Header
            Container(
              width: double.infinity,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.withOpacity(0.80), Colors.teal.withOpacity(0.80)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28)),
              ),
              child:
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                child: Column(
                  children: [
                    SizedBox(height: 10,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [ Image.asset(
                        'lib/assets/images/1.png', // your logo path
                        height: 80,
                      ),
                        // Search Icon → Navigates to your Search Screen
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SearchScreen(), // ✅ Use your existing Search class name
                              ),
                            );
                          },
                          icon: const Icon(Icons.search, size: 30),
                        ),
                      ],
                    ),
                    SizedBox(height: 20,),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        'As the first Balochi digital archive, Kitabambaar offers a vast collection of books, magazines, periodicals, and journals for readers and researchers.',
                        textAlign: TextAlign.justify,
                        style: TextStyle(
                          // height: 1.,
                          color: Colors.black87,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.2,
                        ),
                      ),
                    )

                  ],
                )
              ),

            ),

            const SizedBox(height: 12),

            // Top Category Chips
            SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _topCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _openArchiveById(_topCategories[i].id, _topCategories[i].name),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.80),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black12.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: Center(
                        child: Text(_topCategories[i].name,
                            style: const TextStyle(fontWeight: FontWeight.w500))),
                  ),
                ),
              ),
            ),

            _sectionHeader('Latest Uploads', null),

            _buildHorizontalList(_latestFuture, height: 260, ),

            _sectionHeader('Books', _categoryIds['books']),
            _buildHorizontalList(_booksFuture),

            _sectionHeader('Magazines', _categoryIds['magazines-monthly']),
            _buildHorizontalList(_magazinesFuture),

            _sectionHeader('Dictionaries', _categoryIds['dictionary']),
            _buildHorizontalList(_dictionariesFuture),

            _sectionHeader('Periodicals', _categoryIds['periodicals']),
            _buildHorizontalList(_periodicalsFuture),

            _sectionHeader('Annual Journals', _categoryIds['journals-annual']),
            _buildHorizontalList(_journalsFuture),

            const SizedBox(height: 130),
          ]),
        ),),
      ),
    );
  }
}
