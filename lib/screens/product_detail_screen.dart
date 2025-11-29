import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:http/http.dart' as http;
import '../Services/woo_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final PdfViewerController _pdfController;

  bool _loadingUrl = true;
  bool _urlError = false;
  String? _pdfUrl;
  Uint8List? _pdfBytes;

  bool _expanded = false; // Controls fullscreen
  int _currentPage = 1;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();
    _fetchPdfUrl();
  }

  Future<void> _fetchPdfUrl() async {
    setState(() {
      _loadingUrl = true;
      _urlError = false;
      _pdfBytes = null;
    });

    try {
      // Fetch PDF URL
      final url = await WooService()
          .fetchDearFlipPdf(widget.product.dearflipId!)
          .timeout(const Duration(minutes: 5), onTimeout: () => null);

      if (!mounted) return;

      if (url == null || url.isEmpty) {
        setState(() {
          _urlError = true;
          _loadingUrl = false;
        });
        return;
      }

      setState(() {
        _pdfUrl = url;
      });

      // Fetch PDF bytes safely
      await _loadPdfBytes();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _urlError = true;
        _loadingUrl = false;
      });
    }
  }

  Future<void> _loadPdfBytes() async {
    if (_pdfUrl == null) return;

    try {
      final response = await http
          .get(Uri.parse(_pdfUrl!))
          .timeout(const Duration(minutes: 5));

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          _pdfBytes = response.bodyBytes;
          _loadingUrl = false;
          _urlError = false;
        });
      } else {
        setState(() {
          _urlError = true;
          _loadingUrl = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _urlError = true;
        _loadingUrl = false;
      });
    }
  }

  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final product = widget.product;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _fetchPdfUrl,
            color: Colors.teal,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Product Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: product.imageUrl ?? '',
                      height: 260,
                      fit: BoxFit.cover,
                      memCacheHeight: 900,
                      memCacheWidth: 900,
                      maxWidthDiskCache: 900,
                      placeholder: (_, __) => _shimmer(260, w),
                      errorWidget: (_, __, ___) => GestureDetector(
                        onTap: () => setState(() {}),
                        child: Container(
                          height: 260,
                          color: Colors.grey.shade300,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.refresh,
                                  color: Colors.teal, size: 32),
                              SizedBox(height: 6),
                              Text(
                                "Tap to retry",
                                style: TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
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
                        color: Colors.teal),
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
                          : _shimmer(80, w * 0.95),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // PDF Preview Label
                  Row(
                    children: const [
                      Text(
                        "PDF Preview",
                        style: TextStyle(
                          color: Colors.teal,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // PDF Card Preview with visible expand button
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 500, // increased height
                    width: w,
                    child: _loadingUrl
                        ? _loadingCard()
                        : _urlError
                            ? _errorCard()
                            : Stack(
                                children: [
                                  _pdfBytes != null
                                      ? _buildPdfCard()
                                      : _loadingCard(),
                                  // Expand Button
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _expanded = true),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.teal,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.fullscreen,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Page Counter
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.teal,
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "$_currentPage / $_totalPages",
                                        style:
                                            const TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                  ),
                  const SizedBox(height: 22),
                ],
              ),
            ),
          ),
          // Fullscreen PDF Overlay
          if (_expanded && _pdfBytes != null)
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: SafeArea(
                  child: Stack(
                    children: [
                      SfPdfViewer.memory(
                        _pdfBytes!,
                        controller: _pdfController,
                        enableDoubleTapZooming: true,
                        enableTextSelection: true,
                        onDocumentLoaded: (details) {
                          setState(() {
                            _totalPages = details.document.pages.count;
                          });
                        },
                        onPageChanged: (d) {
                          setState(() => _currentPage = d.newPageNumber);
                        },
                      ),
                      // Close & Page Indicator
                      Positioned(
                        top: 12,
                        right: 12,
                        child: GestureDetector(
                          onTap: () => setState(() => _expanded = false),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "$_currentPage / $_totalPages",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPdfCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SfPdfViewer.memory(
          _pdfBytes!,
          controller: _pdfController,
          enableDoubleTapZooming: true,
          enableTextSelection: true,
          canShowScrollHead: false,
          canShowScrollStatus: false,
          onDocumentLoaded: (details) {
            setState(() {
              _totalPages = details.document.pages.count;
            });
          },
          onPageChanged: (d) {
            setState(() => _currentPage = d.newPageNumber);
          },
        ),
      ),
    );
  }

  Widget _loadingCard() => Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.teal),
        ),
      );

  Widget _errorCard() => Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 32),
              const SizedBox(height: 8),
              const Text("Failed to load PDF"),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _fetchPdfUrl, // Retry button
                child: const Text("Retry"),
              )
            ],
          ),
        ),
      );

  Widget _shimmer(double h, double w) {
    return Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: Colors.teal.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
