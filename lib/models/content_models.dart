/// Model classes for all app entities

class Book {
  final String title;
  final String? imageUrl;
  final String? pdfUrl;

  Book({required this.title, this.imageUrl, this.pdfUrl});
}

class Magazine {
  final String title;
  final String? imageUrl;
  final String? pdfUrl;

  Magazine({required this.title, this.imageUrl, this.pdfUrl});
}

class Blog {
  final String title;
  final String content;

  Blog({required this.title, required this.content});
}

class Journal {
  final String title;
  final String? imageUrl;

  Journal({required this.title, this.imageUrl});
}

class DictionaryEntry {
  final String word;
  final String meaning;

  DictionaryEntry({required this.word, required this.meaning});
}
