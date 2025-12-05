import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:kitab_ambaar/widgets/read_book_widget.dart';
import 'package:shimmer/shimmer.dart';
import '../Services/woo_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isReading = false;

  Product get product => widget.product;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _isReading
          ? null
          : AppBar(
              title: Text(product.name, style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.teal,
              centerTitle: true,
              foregroundColor: Colors.white,
            ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Column(
                children: [
                  Card(
                    color: Colors.white,
                    clipBehavior: Clip.antiAlias,
                    child: Container(
                      constraints: BoxConstraints(
                        maxHeight: h * .50,
                        maxWidth: w * .80,
                        minHeight: h * .50,
                        minWidth: w * .80,
                      ),
                      decoration: BoxDecoration(),
                      child: product.imageUrl == null
                          ? Icon(Icons.error, color: Colors.teal)
                          : CachedNetworkImage(
                              imageUrl: product.imageUrl!,
                              fit: BoxFit.fill,
                              placeholder: (_, __) {
                                return Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  direction: ShimmerDirection.ltr,
                                  highlightColor: Colors.grey.shade100,
                                  child: SizedBox.expand(),
                                );
                              },
                              errorWidget: (_, __, ___) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.broken_image,
                                      size: 53,
                                      color: Colors.teal,
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  // Product Name
                  Text(
                    product.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Short Description
                  Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: product.shortDescription.isNotEmpty
                          ? Html(data: product.shortDescription)
                          : Shimmer.fromColors(
                              baseColor: Colors.grey.shade100,
                              highlightColor: Colors.grey.shade300,
                              child: SizedBox.expand(),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ],
          ),

          Positioned(
            bottom: 10,
            left: 20,
            right: 20,
            child: ElevatedButton.icon(
              icon: Icon(Icons.menu_book, color: Colors.white, size: 33),
              style: ElevatedButton.styleFrom(
                fixedSize: Size(120, 56),
                backgroundColor: Colors.teal.withAlpha(230),
              ),
              onPressed: () {
                setState(() {
                  _isReading = true;
                });
              },
              label: Text(
                'Read',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          // Fullscreen PDF Overlay
          if (_isReading)
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: ReadBookWidget(
                  book: product,
                  onClosed: () {
                    setState(() {
                      _isReading = false;
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
