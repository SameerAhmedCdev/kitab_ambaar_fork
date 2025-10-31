import 'package:flutter/material.dart';
import '../Services/woo_service.dart';
import 'package:kitab_ambaar/models/models.dart';
// import "package:html/parser.dart" as html_parser;

import 'blog_details_screen.dart';


class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  final WooService _service = WooService();
  late Future<List<Blog>> _blogsFuture;

  @override
  void initState() {
    super.initState();
    _blogsFuture = _service.fetchBlogs(perPage: 20);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text(
          'Blogs',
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
        child: FutureBuilder<List<Blog>>(
          future: _blogsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("No blogs found"));
            }

            final blogs = snapshot.data!;

            return ListView.separated(
              padding: const EdgeInsets.all(14),
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemCount: blogs.length,
              itemBuilder: (context, index) {
                final blog = blogs[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlogDetailScreen(blog: blog),
                      ),
                    );
                  },
                  child: _buildBlogCard(blog),
                );
              },
            );
          },
        ),
      ),
    );
  }
  Widget _buildBlogCard(Blog blog) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.teal.withOpacity(0.08),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(14), // 👈 Swapped sides for RTL style
              bottomRight: Radius.circular(14),
            ),
            child: blog.image != null
                ? Image.network(
              blog.image!,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
            )
                : Container(
              width: 120,
              height: 120,
              color: Colors.grey.shade300,
              child: const Icon(Icons.image, size: 40, color: Colors.white),
            ),
          ),

          // Blog Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end, // 👈 Right Alignment
                children: [
                  Text(
                    blog.title,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'BalochiNastaliq', // ✅ Custom Font
                      fontSize: 20,
                      height: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    blog.excerpt.replaceAll(RegExp(r'<[^>]*>'), ''),
                    textAlign: TextAlign.right, // ✅ Right Align
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'BalochiNastaliq', // ✅ Custom Font
                      fontSize: 17,
                      height: 1.5,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }




}
