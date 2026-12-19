class Book {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final String description;
  final int totalCopies;
  final int availableCopies;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.description,
    required this.totalCopies,
    required this.availableCopies,
  });

  factory Book.fromMap(String id, Map<String, dynamic> data) => Book(
    id: id,
    title: (data['title'] ?? '').toString(),
    author: (data['author'] ?? '').toString(),
    isbn: (data['isbn'] ?? '').toString(),
    category: (data['category'] ?? '').toString(),
    description: (data['description'] ?? '').toString(),
    totalCopies: (data['totalCopies'] as num?)?.toInt() ?? 0,
    availableCopies: (data['availableCopies'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'author': author,
    'isbn': isbn,
    'category': category,
    'description': description,
    'totalCopies': totalCopies,
    'availableCopies': availableCopies,
  };

  Book copyWith({
    String? title, String? author, String? isbn, String? category,
    String? description, int? totalCopies, int? availableCopies,
  }) => Book(
    id: id,
    title: title ?? this.title,
    author: author ?? this.author,
    isbn: isbn ?? this.isbn,
    category: category ?? this.category,
    description: description ?? this.description,
    totalCopies: totalCopies ?? this.totalCopies,
    availableCopies: availableCopies ?? this.availableCopies,
  );
}
