import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:kitab_ambaar/Services/woo_service.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ReadBookWidget extends StatefulWidget {
  const ReadBookWidget({super.key, required this.book, required this.onClosed});
  final Product book;
  final void Function() onClosed;

  @override
  State<ReadBookWidget> createState() => _ReadBookWidgetState();
}

class _ReadBookWidgetState extends State<ReadBookWidget> {
  PdfViewerController? _controller;
  WooService wooService = WooService();

  bool _isLoadingPdf = false;

  String? _errorMessage;
  String? _pdfUrl;

  List<int> bytes = [];

  Future<String?> _getPdfUrl() async {
    final bookid = widget.book.dearflipId;
    if (bookid == null) return null;

    final pdfUrl = await wooService.fetchDearFlipPdf(bookid);
    return pdfUrl;
  }

  Future<void> _loadPdf() async {
    try {
      if (mounted) {
        setState(() {
          _isLoadingPdf = true;
          _errorMessage = null;
        });
      }
      final String? pdfUrl = await _getPdfUrl();
      if (pdfUrl == null) return;

      final res = await NetworkAssetBundle(Uri.parse(pdfUrl)).load(pdfUrl);
      if (mounted) {
        setState(() {
          bytes = res.buffer.asUint8List();
        });
      }
    } on SocketException {
      if (mounted) {
        setState(() {
          _errorMessage = 'You are offline!';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load book, Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPdf = false;
        });
      }
    }
  }

  @override
  void initState() {
    _controller = PdfViewerController();
    _loadPdf();

    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Card(
        color: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            SfPdfViewer.memory(
              Uint8List.fromList(bytes),
              controller: _controller,
              enableDoubleTapZooming: true,
              canShowPageLoadingIndicator: true,
              onDocumentLoaded: (details) {
                setState(() {});
              },
              onDocumentLoadFailed: (details) {
                if (!_isLoadingPdf && _pdfUrl != null) {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(details.description)));
                }
              },
              canShowScrollHead: false,
              pageLayoutMode: PdfPageLayoutMode.single,
            ),

            if (_isLoadingPdf)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Please wait, while we load your book!',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .80,
                      height: 15,
                      child: LinearProgressIndicator(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            if (!_isLoadingPdf && _errorMessage != null)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_errorMessage!),
                    ElevatedButton.icon(
                      icon: Icon(Icons.restart_alt),
                      onPressed: _loadPdf,
                      label: Text('Retry'),
                    ),
                  ],
                ),
              ),
            // Close & Page Indicator
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => widget.onClosed(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _buildButton(
                Text(
                  '${_controller?.pageNumber}/${_controller?.pageCount}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(Widget label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal,
        borderRadius: BorderRadius.circular(8),
      ),
      child: label,
    );
  }
}
