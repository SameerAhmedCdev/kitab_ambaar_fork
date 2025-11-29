import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kitab_ambaar/models/models.dart';

/// Category model
class Category {
  final int id;
  final String name;
  final String slug;

  Category({required this.id, required this.name, required this.slug});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}

/// Product model (includes DearFlip integration)
class Product {
  final int id;
  final String name;
  final String description;
  final String shortDescription;
  final String? price;
  final String? imageUrl;
  final int? dearflipId;
  final String? pdfUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    this.price,
    this.imageUrl,
    this.dearflipId,
    this.pdfUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    String? image;
    if (json['images'] != null && json['images'].isNotEmpty) {
      image = json['images'][0]['src'];
    }

    final description = json['description'] ?? '';
    final shortDescription = json['short_description'] ?? '';

    // 🔍 Extract DearFlip ID (e.g. window.option_df_6104)
    final flipIdMatch = RegExp(r'option_df_(\d+)').firstMatch(description);
    final dearflipId =
    flipIdMatch != null ? int.tryParse(flipIdMatch.group(1)!) : null;

    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      description: description,
      shortDescription: shortDescription,
      price: json['price']?.toString(),
      imageUrl: image,
      dearflipId: dearflipId,
      pdfUrl: null,
    );
  }
}

/// WooCommerce + WordPress API service
class WooService {
  final String baseUrl = "https://kitabambaar.com/wp-json";
  final String consumerKey = "ck_e1ed1b8d653979065ee8ae669dc8b5b6118105d4";
  final String consumerSecret = "cs_747fd753875a9c6d41b2a225ca9bd41d0f4a631d";


  // 🗂 Fetch product categories
  Future<List<Category>> fetchCategories() async {
  final url = Uri.parse(
    '$baseUrl/wc/v3/products/categories?consumer_key=$consumerKey&consumer_secret=$consumerSecret&per_page=100',
  );
  final res = await http.get(url);

  if (res.statusCode == 200) {
    final List<dynamic> list = json.decode(res.body);

    return list
        .map((e) => Category.fromJson(e))
        .where((c) => c.slug != "uncategorized") // removing uncatogorized catagory from the list!
        .toList();
  } else {
    throw Exception('Failed to load categories (${res.statusCode})');
  }
}


  // 📚 Fetch WooCommerce products
  Future<List<Product>> fetchProducts({
    int? categoryId,
    int perPage = 20,
    int page = 1,
  }) async {
    var uri =
        '$baseUrl/wc/v3/products?consumer_key=$consumerKey&consumer_secret=$consumerSecret'
        '&per_page=$perPage&page=$page';

    if (categoryId != null) {
      uri += '&category=$categoryId';
    }

    final res = await http.get(Uri.parse(uri));

    if (res.statusCode == 200) {
      final List<dynamic> list = json.decode(res.body);
      return list.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products (${res.statusCode})');
    }
  }
  Future<List<Blog>> fetchBlogs({int perPage = 10, int page = 1}) async {
    final url = Uri.parse(
        "$baseUrl/wp/v2/posts?per_page=$perPage&page=$page&_embed"
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Blog.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load blogs (${response.statusCode})");
    }
  }Future<List<Product>> searchProducts(String query, {int perPage = 50}) async {
    final url = Uri.parse("$baseUrl/wp-json/wc/v3/products").replace(queryParameters: {
      "search": query,
      "per_page": perPage.toString(),
      "orderby": "relevance",
      "order": "desc",
      "consumer_key": consumerKey,
      "consumer_secret": consumerSecret,
    });

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map<Product>((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception("Failed to search products: ${response.body}");
    }
  }



  // 📄 Fetch PDF URL from DearFlip REST API
  Future<String?> fetchDearFlipPdf(int flipId) async {
    final url = Uri.parse('$baseUrl/dearflip/v1/pdf/$flipId');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['pdf'];
    } else {
      print('❌ Failed to fetch PDF for ID $flipId (${res.statusCode})');
      return null;
    }
  }
}
