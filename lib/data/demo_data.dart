import '../models/book.dart';
import '../models/library_member.dart';
import '../models/borrow_record.dart';

class DemoData {
  static final books = <Book>[
    const Book(id: 'B001', title: 'Clean Code', author: 'Robert C. Martin',
      isbn: '9780132350884', category: 'Software Engineering',
      description: 'A practical guide to writing readable, maintainable software.',
      totalCopies: 5, availableCopies: 3),
    const Book(id: 'B002', title: 'The Pragmatic Programmer', author: 'David Thomas',
      isbn: '9780135957059', category: 'Programming',
      description: 'Practical techniques for becoming a more effective programmer.',
      totalCopies: 4, availableCopies: 2),
    const Book(id: 'B003', title: 'Introduction to Algorithms', author: 'Thomas H. Cormen',
      isbn: '9780262046305', category: 'Computer Science',
      description: 'A comprehensive introduction to algorithms and their analysis.',
      totalCopies: 3, availableCopies: 0),
    const Book(id: 'B004', title: 'Database System Concepts', author: 'Abraham Silberschatz',
      isbn: '9780078022159', category: 'Databases',
      description: 'Core concepts and practical foundations of database systems.',
      totalCopies: 6, availableCopies: 4),
    const Book(id: 'B005', title: 'Flutter in Action', author: 'Eric Windmill',
      isbn: '9781617296147', category: 'Mobile Development',
      description: 'Build professional mobile applications with Flutter.',
      totalCopies: 3, availableCopies: 2),
  ];

  static final members = <LibraryMember>[
    const LibraryMember(id: 'M001', name: 'Ayesha Khan', email: 'ayesha@example.com', studentId: 'AU-24001'),
    const LibraryMember(id: 'M002', name: 'Ali Raza', email: 'ali@example.com', studentId: 'AU-24002'),
    const LibraryMember(id: 'M003', name: 'Sara Ahmed', email: 'sara@example.com', studentId: 'AU-24003'),
  ];

  static final borrows = <BorrowRecord>[
    BorrowRecord(id: 'BR-101', memberName: 'Ayesha Khan', bookTitle: 'Clean Code',
      issueDate: DateTime.now().subtract(const Duration(days: 5)),
      dueDate: DateTime.now().add(const Duration(days: 9)), status: 'Issued'),
    BorrowRecord(id: 'BR-102', memberName: 'Ali Raza', bookTitle: 'The Pragmatic Programmer',
      issueDate: DateTime.now().subtract(const Duration(days: 20)),
      dueDate: DateTime.now().subtract(const Duration(days: 6)), status: 'Overdue'),
  ];
}
