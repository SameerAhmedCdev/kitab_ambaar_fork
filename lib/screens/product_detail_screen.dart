import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../Services/woo_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? pdfUrl;
  bool isLoadingPdf = false;
  String? errorMessage;

  final PdfViewerController _pdfController = PdfViewerController();
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  bool _isFullscreen = false;
  int _totalPages = 0;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadPdfUrl();
  }

  Future<void> _loadPdfUrl() async {
    if (widget.product.dearflipId == null) {
      setState(() => errorMessage = "No DearFlip ID found for this product.");
      return;
    }

    setState(() {
      isLoadingPdf = true;
      errorMessage = null;
    });

    try {
      final url = await WooService().fetchDearFlipPdf(widget.product.dearflipId!);
      if (url == null || url.isEmpty) {
        setState(() {
          errorMessage = "No PDF URL found.";
          isLoadingPdf = false;
        });
        return;
      }

      setState(() {
        pdfUrl = url;
        isLoadingPdf = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = "Failed to load PDF: $e";
        isLoadingPdf = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 3,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼 Product Image with shadow
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? Image.network(product.imageUrl!, height: 250, fit: BoxFit.cover)
                      : const Icon(Icons.image_not_supported, size: 80, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 🏷 Name
            Text(
              product.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // 📦 Card style info block
            Container(width: MediaQuery.sizeOf(context).width-20,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Description', style: TextStyle(fontSize: 20, color: Colors.teal, fontWeight: FontWeight.bold, ),),
                  SizedBox(height: 5,),
                  if (product.shortDescription != null && product.shortDescription!.isNotEmpty)
                    Text(
                      _stripHtml(product.shortDescription!),
                      style: const TextStyle(fontSize: 16, height: 1.4),
                    ),
                  const SizedBox(height: 12),
                  if (product.description != null && product.description!.isNotEmpty)
                    Text(
                      _stripHtml(product.description!),
                      style: const TextStyle(fontSize: 15, color: Colors.black54, height: 1.5),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text(
              "Book Preview",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 12),

            if (isLoadingPdf)
              const Center(child: CircularProgressIndicator(color: Colors.teal))
            else if (errorMessage != null)
              Center(
                child: Text(errorMessage!, style: const TextStyle(color: Colors.red)),
              )
            else if (pdfUrl != null)
                _buildPdfViewer(context)
              else
                const Center(child: Text("No PDF available", style: TextStyle(color: Colors.grey))),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfViewer(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 520,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.teal.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SfPdfViewer.network(
              pdfUrl!,
              key: _pdfViewerKey,
              controller: _pdfController,
              canShowScrollHead: true,
              enableDoubleTapZooming: true,
              onDocumentLoaded: (details) {
                setState(() => _totalPages = details.document.pages.count);
              },
              onPageChanged: (details) {
                setState(() => _currentPage = details.newPageNumber);
              },
            ),
          ),
        ),

        // fullscreen btn
        Positioned(
          top: 10,
          right: 10,
          child: CircleAvatar(
            backgroundColor: Colors.teal,
            child: IconButton(
              icon: const Icon(Icons.fullscreen, color: Colors.white),
              onPressed: _openFullscreen,
            ),
          ),
        ),

        if (_totalPages > 0)
          Positioned(
            bottom: 10,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Page $_currentPage / $_totalPages",
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
      ],
    );
  }

  void _openFullscreen() {
    setState(() => _isFullscreen = true);

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            SafeArea(
              child: SfPdfViewer.network(
                pdfUrl!,
                controller: _pdfController,
                key: GlobalKey(),
                canShowScrollHead: true,
                enableTextSelection: true,
                onDocumentLoaded: (details) {
                  setState(() => _totalPages = details.document.pages.count);
                },
                onPageChanged: (details) {
                  setState(() => _currentPage = details.newPageNumber);
                },
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.fullscreen_exit, color: Colors.black, size: 30),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _isFullscreen = false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _stripHtml(String htmlText) {
    // Remove <script>...</script> blocks
    htmlText = htmlText.replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true), '');

    // Remove DearFlip JS variables
    htmlText = htmlText.replaceAll(RegExp(r'window\.option_df_.*?;', dotAll: true), '');

    // Remove any leftover braces or JS garbage
    htmlText = htmlText.replaceAll(RegExp(r'\{.*?\}', dotAll: true), '');

    // Remove remaining HTML tags
    htmlText = htmlText.replaceAll(RegExp(r'<[^>]*>'), '');

    return htmlText.trim();
  }

}
