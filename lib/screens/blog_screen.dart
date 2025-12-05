import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../Services/woo_service.dart';
import 'package:kitab_ambaar/models/models.dart';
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

  void _refresh() {
    setState(() {
      _blogsFuture = _service.fetchBlogs(perPage: 20);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Blogs',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.withOpacity(0.80),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<List<Blog>>(
          future: _blogsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildShimmerList();
            }

            if (snapshot.hasError ||
                !snapshot.hasData ||
                snapshot.data!.isEmpty) {
              return Center(
                child: Text(
                  "No blogs found",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              );
            }

            final blogs = snapshot.data!;

            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: ListView.separated(
                padding: const EdgeInsets.all(14),
                physics: const ClampingScrollPhysics(),
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemCount: blogs.length,
                itemBuilder: (context, index) {
                  final blog = blogs[index];

                  final title = blog.title.trim().isEmpty
                      ? "Untitled"
                      : blog.title.trim();
                  final excerpt =
                      blog.excerpt
                          .replaceAll(RegExp(r'<[^>]*>'), '')
                          .trim()
                          .isEmpty
                      ? ""
                      : blog.excerpt.replaceAll(RegExp(r'<[^>]*>'), '').trim();

                  final heroTag = "blog_${blog.id}"; // fallback if id null

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 500),
                          pageBuilder: (_, animation, __) {
                            return FadeTransition(
                              opacity: animation,
                              child: BlogDetailScreen(blog: blog),
                            );
                          },
                        ),
                      );
                    },
                    child: _buildBlogCard(blog, title, excerpt, heroTag),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  /// Shimmer Placeholder
  Widget _buildShimmerList() {
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: 8,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  /// Blog Card
  Widget _buildBlogCard(
    Blog blog,
    String title,
    String excerpt,
    String heroTag,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.93),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Hero(
            tag: heroTag,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
              child: SizedBox(
                width: 120,
                height: 120,
                child: blog.image != null && blog.image!.isNotEmpty
                    ? Image.network(
                        blog.image!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(color: Colors.grey),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      )
                    : Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.image),
                      ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'BalochiNastaliq',
                      fontSize: 20,
                      height: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    excerpt,
                    textAlign: TextAlign.right,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'BalochiNastaliq',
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
