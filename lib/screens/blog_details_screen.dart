import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import "package:html/parser.dart" as html_parser;
import 'package:kitab_ambaar/models/models.dart';

class BlogDetailScreen extends StatefulWidget {
  final Blog blog;
  const BlogDetailScreen({super.key, required this.blog});

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  double fontSize = 20;
  double lineHeight = 1.7;
  bool isDarkMode = false;

  late String cleanedTitle;
  late String cleanedContent;

  @override
  void initState() {
    super.initState();
    cleanedTitle = cleanHtml(widget.blog.title);
    cleanedContent = cleanHtml(widget.blog.content);
  }

  String cleanHtml(String html) {
    try {
      final doc = html_parser.parse(html);

      doc.querySelectorAll('style, script').forEach((e) => e.remove());

      String cleaned = doc.body?.innerHtml ?? "";

      cleaned = cleaned
          .replaceAll(RegExp(r'@font-face[\s\S]*?\}', multiLine: true), '')
          .replaceAll(RegExp(r'https?:\/\/\S+'), '')
          .replaceAll(RegExp(r'font-[^;]+;?'), '')
          .replaceAll(RegExp(r'&nbsp;'), ' ')
          .replaceAll(RegExp(r'\s{2,}'), ' ')
          .trim();

      return cleaned;
    } catch (e) {
      debugPrint('HTML cleaning error: $e');
      return html; // fallback: return raw HTML if cleaning fails
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = isDarkMode ? Colors.black : Colors.white;
    final titleColor = isDarkMode ? Colors.tealAccent : Colors.teal.shade800;
    final bodyColor = isDarkMode ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor:
            isDarkMode ? Colors.black.withOpacity(0.9) : Colors.teal.withOpacity(0.80),
        elevation: 0,
        centerTitle: true,
        title: Text(
          cleanedTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'BalochiNastaliq',
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _openReaderControls,
          )
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.blog.image != null && widget.blog.image!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    widget.blog.image!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(Icons.broken_image, size: 50, color: Colors.red),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Html(
              data: "<h2>$cleanedTitle</h2><br>$cleanedContent",
              style: {
                "body": Style(
                  fontSize: FontSize(fontSize),
                  lineHeight: LineHeight(lineHeight),
                  fontFamily: 'BalochiNastaliq',
                  color: bodyColor,
                  textAlign: TextAlign.right,
                ),
                "h2": Style(
                  fontSize: FontSize(fontSize + 4),
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                  textAlign: TextAlign.right,
                ),
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _openReaderControls() {
    double modalFontSize = fontSize;
    double modalLineHeight = lineHeight;
    bool modalIsDark = isDarkMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final modalTextColor = modalIsDark ? Colors.white : Colors.black;
            final activeColor = modalIsDark ? Colors.tealAccent : Colors.blue;

            return Container(
              decoration: BoxDecoration(
                color: modalIsDark ? Colors.grey[900] : Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Font Size", style: TextStyle(color: modalTextColor)),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove, color: modalTextColor),
                            onPressed: () {
                              setModalState(() =>
                                  modalFontSize = (modalFontSize - 2).clamp(16.0, 72.0));
                              setState(() => fontSize = modalFontSize);
                            },
                          ),
                          Text(modalFontSize.toInt().toString(),
                              style: TextStyle(color: modalTextColor)),
                          IconButton(
                            icon: Icon(Icons.add, color: modalTextColor),
                            onPressed: () {
                              setModalState(() =>
                                  modalFontSize = (modalFontSize + 2).clamp(16.0, 72.0));
                              setState(() => fontSize = modalFontSize);
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Line Spacing", style: TextStyle(color: modalTextColor)),
                      SizedBox(
                        width: 200,
                        child: Slider(
                          value: modalLineHeight,
                          min: 1.0,
                          max: 3.0,
                          divisions: 20,
                          activeColor: activeColor,
                          onChanged: (val) {
                            setModalState(() => modalLineHeight = val);
                            setState(() => lineHeight = modalLineHeight);
                          },
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    value: modalIsDark,
                    title: Text("Night Mode", style: TextStyle(color: modalTextColor)),
                    onChanged: (val) {
                      setModalState(() => modalIsDark = val);
                      setState(() => isDarkMode = modalIsDark);
                    },
                    activeColor: activeColor,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Done", style: TextStyle(color: modalTextColor)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
