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
  double fontSize = 28;
  double lineHeight = 1.8;
  bool isDarkMode = false;

  String cleanHtml(String html) {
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
  }

  @override
  Widget build(BuildContext context) {
    final title = cleanHtml(widget.blog.title);
    final content = cleanHtml(widget.blog.content);

    final bg = isDarkMode ? Colors.black : Colors.white;
    final titleColor = isDarkMode ? Colors.tealAccent : Colors.teal.shade800;
    final bodyColor = isDarkMode ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDarkMode
            ? Colors.black.withOpacity(0.9)
            : Colors.teal.withOpacity(0.80),
        elevation: 0,
        centerTitle: true,
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'BalochiNastaliq',
            fontSize: 20,
            color: bodyColor,
          ),
          textAlign: TextAlign.right,
        ),
        iconTheme: IconThemeData(color: bodyColor),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: bodyColor),
            onPressed: _openReaderControls,
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Colors.black87,
              Colors.black87,
              Colors.black,
            ],
          )
              : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white,
              Colors.teal.shade100,
              Colors.teal.shade200,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (widget.blog.image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(widget.blog.image!, fit: BoxFit.cover),
                ),
              const SizedBox(height: 20),

              // ✅ HTML rendering with preserved formatting
              Html(
                data: "<h2>$title</h2><br>$content",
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
            final modalTextColor =
            modalIsDark ? Colors.white : Colors.black;
            final activeColor =
            modalIsDark ? Colors.tealAccent : Colors.blue;

            return Container(
              decoration: BoxDecoration(
                color: modalIsDark ? Colors.grey[900] : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              padding: const EdgeInsets.all(18),
              child: Column(

              mainAxisSize: MainAxisSize.min,
                children: [
                  // Font Size
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Font Size",
                          style: TextStyle(color: modalTextColor)),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove, color: modalTextColor),
                            onPressed: () {
                              setModalState(() =>
                              modalFontSize = (modalFontSize - 2)
                                  .clamp(16.0, 72.0));
                              setState(() => fontSize = modalFontSize);
                            },
                          ),
                          Text(modalFontSize.toInt().toString(),
                              style: TextStyle(color: modalTextColor)),
                          IconButton(
                            icon: Icon(Icons.add, color: modalTextColor),
                            onPressed: () {
                              setModalState(() =>
                              modalFontSize = (modalFontSize + 2)
                                  .clamp(16.0, 72.0));
                              setState(() => fontSize = modalFontSize);
                            },
                          ),
                        ],
                      )
                    ],
                  ),

                  // Line Spacing
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Line Spacing",
                          style: TextStyle(color: modalTextColor)),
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

                  // Dark Mode Toggle
                  SwitchListTile(
                    value: modalIsDark,
                    title: Text("Night Mode",
                        style: TextStyle(color: modalTextColor)),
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
                      child: Text("Done",
                          style: TextStyle(color: modalTextColor)),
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
