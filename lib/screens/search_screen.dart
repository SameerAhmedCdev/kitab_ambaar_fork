import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import '../Services/woo_service.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Product> _results = [];
  bool _loading = false;
  String? _errorMessage;

  Timer? _debounce;

  // WooCommerce API (do not display keys in UI)
  final String _baseUrl = "https://kitabambaar.com/wp-json/wc/v3/products";
  final String _consumerKey = "ck_e1ed1b8d653979065ee8ae669dc8b5b6118105d4"; // internal only
  final String _consumerSecret = "cs_747fd753875a9c6d41b2a225ca9bd41d0f4a631d"; // internal only

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      search(query);
    });
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final url = Uri.parse(_baseUrl).replace(queryParameters: {
      "search": query,
      "status": "publish",
      "per_page": "50",
      "consumer_key": _consumerKey,
      "consumer_secret": _consumerSecret,
    });

    try {
      final res = await http.get(url).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        try {
          final List data = jsonDecode(res.body);
          final List<Product> products = [];

          for (var e in data) {
            try {
              products.add(Product.fromJson(e));
            } catch (_) {
              // Skip invalid product entries
            }
          }

          setState(() {
            _results = products;
            if (_results.isEmpty) _errorMessage = "No products found.";
          });
        } catch (_) {
          setState(() {
            _errorMessage = "Invalid response from server.";
            _results = [];
          });
        }
      } else {
        setState(() {
          _errorMessage = "Error loading products. Status code: ${res.statusCode}";
        });
      }
    } catch (_) {
      setState(() {
        _errorMessage = "Something went wrong. Please try again.";
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.withOpacity(0.80),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _controller,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.teal),
                  hintText: "Search books, journals, magazines...",
                ),
              ),
            ),
          ),

          // Loading indicator
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: CircularProgressIndicator(color: Colors.teal),
            ),

          // Error message
          if (_errorMessage != null && !_loading)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          // Product list
          Expanded(
            child: _results.isEmpty && !_loading
                ? const Center(child: Text("Search something to begin..."))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final p = _results[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: p.imageUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: p.imageUrl!,
                                    width: 60,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      width: 60,
                                      height: 80,
                                      color: Colors.teal.shade100,
                                      child: const Icon(Icons.menu_book, color: Colors.teal),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      width: 60,
                                      height: 80,
                                      color: Colors.teal.shade100,
                                      child: const Icon(Icons.broken_image, color: Colors.teal),
                                    ),
                                  )
                                : Container(
                                    width: 60,
                                    height: 80,
                                    color: Colors.teal.shade100,
                                    child: const Icon(Icons.menu_book, color: Colors.teal),
                                  ),
                          ),
                          title: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.chevron_right, color: Colors.teal),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
