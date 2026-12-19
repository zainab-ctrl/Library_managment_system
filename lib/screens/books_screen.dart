
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../models/book.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// =====================================================
// BOOKS SCREEN
// =====================================================

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LibraryProvider>();

    final books = p.books.where((b) {
      final searchText =
          '${b.title} ${b.author} ${b.isbn} ${b.category}'
              .toLowerCase();

      return searchText.contains(query.toLowerCase());
    }).toList();

    return Column(
      children: [
        // SEARCH BAR

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: TextField(
            onChanged: (v) {
              setState(() {
                query = v;
              });
            },
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search title, author or ISBN',
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          query = '';
                        });
                      },
                    )
                  : null,
            ),
          ),
        ),

        // BOOK COUNT

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Library Collection',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${p.books.length}/100 Books',
                style: const TextStyle(
                  color: AppColors.forest,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // BOOK LIST

        Expanded(
          child: p.loading && p.books.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : books.isEmpty
                  ? const EmptyState(
                      'No books match your search.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: books.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 9),
                      itemBuilder: (context, i) {
                        final b = books[i];

                        return Card(
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.all(12),

                            leading: Container(
                              width: 48,
                              height: 62,
                              decoration: BoxDecoration(
                                color: AppColors.sage.withValues(
                                  alpha: 0.25,
                                ),
                                borderRadius:
                                    BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.menu_book,
                                color: AppColors.forest,
                              ),
                            ),

                            title: Text(
                              b.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            subtitle: Text(
                              '${b.author}\n'
                              '${b.category}\n'
                              '${b.availableCopies} available',
                            ),

                            isThreeLine: true,

                            trailing: const Icon(
                              Icons.chevron_right,
                            ),

                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BookDetailsScreen(book: b),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
        ),

        // LIBRARIAN ACTIONS

        if (p.isLibrarian)
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // ADD DEMO BOOKS

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: p.books.length >= 100
                        ? null
                        : () async {
                            try {
                              await context
                                  .read<LibraryProvider>()
                                  .seedDemoBooksTo100();

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Demo books added successfully!',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(e.toString()),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.library_add),
                    label: Text(
                      p.books.length >= 100
                          ? 'Library Full (100/100)'
                          : 'Add Demo Books (${p.books.length}/100)',
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ADD NEW BOOK

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: p.books.length >= 100
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const BookFormScreen(),
                              ),
                            );
                          },
                    icon: const Icon(Icons.add),
                    label: const Text('Add New Book'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// =====================================================
// BOOK DETAILS SCREEN
// =====================================================

class BookDetailsScreen extends StatelessWidget {
  final Book book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final admin = context.read<LibraryProvider>().isLibrarian;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // BOOK IMAGE PLACEHOLDER

          Container(
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.sage.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.menu_book,
              size: 70,
              color: AppColors.forest,
            ),
          ),

          const SizedBox(height: 20),

          // BOOK TITLE

          Text(
            book.title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
            ),
          ),

          Text(
            book.author,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 16,
            ),
          ),

          const Divider(height: 30),

          // BOOK INFORMATION

          _row('ISBN', book.isbn),

          _row('Category', book.category),

          _row(
            'Total copies',
            '${book.totalCopies}',
          ),

          _row(
            'Available copies',
            '${book.availableCopies}',
          ),

          const SizedBox(height: 16),

          const Text(
            'About this book',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          Text(book.description),

          const SizedBox(height: 24),

          // MEMBER REQUEST BUTTON

          if (!admin)
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await context
                      .read<LibraryProvider>()
                      .reserveBook(book);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Your reservation request was sent.',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Could not send request: $e',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(
                book.availableCopies > 0
                    ? 'Request This Book'
                    : 'Join Reservation Queue',
              ),
            ),

          // LIBRARIAN DELETE BUTTON

          if (admin)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),

              icon: const Icon(Icons.delete_outline),

              label: const Text('Delete Book'),

              onPressed: () async {
                // CONFIRMATION DIALOG

                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text('Delete Book?'),

                      content: Text(
                        'Are you sure you want to delete '
                        '"${book.title}"?',
                      ),

                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              dialogContext,
                              false,
                            );
                          },
                          child: const Text('Cancel'),
                        ),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.pop(
                              dialogContext,
                              true,
                            );
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    );
                  },
                );

                if (confirm != true || !context.mounted) {
                  return;
                }

                // DELETE FROM FIRESTORE

                try {
                  await context
                      .read<LibraryProvider>()
                      .deleteBook(book.id);

                  if (!context.mounted) return;

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Book deleted successfully.',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Could not delete book: $e',
                      ),
                    ),
                  );
                }
              },
            ),
        ],
      ),
    );
  }

  // INFORMATION ROW

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// ADD NEW BOOK SCREEN
// =====================================================

class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key});

  @override
  State<BookFormScreen> createState() =>
      _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final formKey = GlobalKey<FormState>();

  final title = TextEditingController();
  final author = TextEditingController();
  final isbn = TextEditingController();

  final category = TextEditingController(
    text: 'Computer Science',
  );

  final copies = TextEditingController(text: '1');

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    isbn.dispose();
    category.dispose();
    copies.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add a Book'),
      ),

      body: Form(
        key: formKey,

        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // TITLE

            _field(
              title,
              'Book Title',
            ),

            // AUTHOR

            _field(
              author,
              'Author',
            ),

            // ISBN

            _field(
              isbn,
              'ISBN',
            ),

            // CATEGORY

            _field(
              category,
              'Category',
            ),

            // COPIES

            _field(
              copies,
              'Total Copies',
              number: true,
            ),

            const SizedBox(height: 20),

            // SAVE BUTTON

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),

                label: const Text('Save Book'),

                onPressed: () async {
                  if (!formKey.currentState!.validate()) {
                    return;
                  }

                  final count = int.tryParse(copies.text);

                  if (count == null || count <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Enter a valid number of copies.',
                        ),
                      ),
                    );
                    return;
                  }

                  try {
                    final book = Book(
                      id: '',
                      title: title.text.trim(),
                      author: author.text.trim(),
                      isbn: isbn.text.trim(),
                      category: category.text.trim(),
                      description: '',
                      totalCopies: count,
                      availableCopies: count,
                    );

                    await context
                        .read<LibraryProvider>()
                        .addBook(book);

                    if (!context.mounted) return;

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Book saved successfully!',
                        ),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Could not save book: $e',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FORM FIELD

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: TextFormField(
        controller: controller,

        keyboardType: number
            ? TextInputType.number
            : TextInputType.text,

        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (number) {
            final parsed = int.tryParse(value);

            if (parsed == null || parsed <= 0) {
              return 'Enter a valid positive number';
            }
          }

          return null;
        },

        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
