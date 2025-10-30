class Blog {
  final int id;
  final String title;
  final String excerpt;
  final String content;
  final String? image;

  Blog({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    this.image,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      id: json['id'],
      title: json['title']['rendered'],
      excerpt: json['excerpt']['rendered'],
      content: json['content']['rendered'],
      image: json['_embedded']?['wp:featuredmedia']?[0]?['source_url'],
    );
  }
}
