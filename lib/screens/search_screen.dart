import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../Services/woo_service.dart';
import '../models/models.dart';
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

  final String baseUrl = "https://kitabambaar.com/wp-json/wc/v3/products";
  final String key = "ck_e1ed1b8d653979065ee8ae669dc8b5b6118105d4";
  final String secret = "cs_747fd753875a9c6d41b2a225ca9bd41d0f4a631d";

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }

    setState(() => _loading = true);

    final url = Uri.parse(baseUrl).replace(queryParameters: {
      "search": query,
      "status": "publish",
      "per_page": "50",
      "consumer_key": key,
      "consumer_secret": secret,
    });

    try {
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _results = data.map((e) => Product.fromJson(e)).toList();
        });
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: Text(
      'Search',
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    backgroundColor: Colors.teal.withOpacity(0.80),
    centerTitle: true,
    elevation: 4,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
    bottom: Radius.circular(20),
    ),
    ),
    ),

    body: Container(decoration: BoxDecoration(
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
      child: Column(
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
                  onChanged: search,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.teal),
                    hintText: "Search books, journals, magazines...",
                  ),
                ),
              ),
            ),

            if (_loading) const Padding(
              padding: EdgeInsets.only(top: 20),
              child: CircularProgressIndicator(color: Colors.teal),
            ),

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
                            ? Image.network(p.imageUrl!,
                            width: 60, height: 80, fit: BoxFit.cover)
                            : Container(
                            width: 60, height: 80,
                            color: Colors.teal.shade100,
                            child: const Icon(Icons.menu_book, color: Colors.teal)),
                      ),
                      title: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: const Icon(Icons.chevron_right, color: Colors.teal),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(product: p),
                        ));
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
    ),
    );
  }
}
