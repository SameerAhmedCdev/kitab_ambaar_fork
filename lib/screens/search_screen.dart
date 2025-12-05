import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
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
  final WooService _service = WooService();

  List<Product> _results = [];
  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _results = [];
          _errorMessage = null;
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _errorMessage = null;
        _results = [];
      });
    }

    try {
      final List<Product> products = await _service.searchProducts(query);
      if (mounted) {
        setState(() {
          _results = products;
          if (_results.isEmpty) {
            _errorMessage = "No books found. Try something else.";
          }
        });
      }
    } on SocketException {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('You are offline!')));
        _results = [];
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Something went wrong. Please try again.";
          _results = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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
        backgroundColor: Colors.teal.withAlpha(205),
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
                onSubmitted: search,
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
            child: _results.isEmpty && !_loading && _errorMessage == null
                ? const Center(child: Text("Search something to begin..."))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final p = _results[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                                      child: const Icon(
                                        Icons.menu_book,
                                        color: Colors.teal,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                          width: 60,
                                          height: 80,
                                          color: Colors.teal.shade100,
                                          child: const Icon(
                                            Icons.broken_image,
                                            color: Colors.teal,
                                          ),
                                        ),
                                  )
                                : Container(
                                    width: 60,
                                    height: 80,
                                    color: Colors.teal.shade100,
                                    child: const Icon(
                                      Icons.menu_book,
                                      color: Colors.teal,
                                    ),
                                  ),
                          ),
                          title: Text(
                            p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.teal,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailScreen(product: p),
                              ),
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
