
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/library_member.dart';
import '../models/borrow_record.dart';

class LibraryProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const int finePerDay = 20;
  static const int defaultLoanDays = 14;
  static const int maximumBooks = 100;

  bool isLibrarian = false;

  String uid = '';
  String userName = '';
  String userEmail = '';

  bool loading = false;
  String? loadError;

  List<Book> books = [];
  List<LibraryMember> members = [];
  List<BorrowRecord> borrows = [];
  List<String> reservations = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _booksSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _membersSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _borrowsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reservationsSub;

  String? _configuredUid;

  // --------------------------------------------------
  // USER CONFIGURATION
  // --------------------------------------------------

  void configureUser({
    required String uid,
    required String role,
    required String name,
    required String email,
  }) {
    final librarian = role.toLowerCase() == 'librarian';

    if (_configuredUid == uid &&
        isLibrarian == librarian) {
      return;
    }

    _configuredUid = uid;
    this.uid = uid;
    userName = name;
    userEmail = email;
    isLibrarian = librarian;

    _startFirestoreStreams();
  }

  // --------------------------------------------------
  // FIRESTORE STREAMS
  // --------------------------------------------------

  void _startFirestoreStreams() {
    loading = true;
    loadError = null;

    books = [];
    members = [];
    borrows = [];
    reservations = [];

    notifyListeners();

    _booksSub?.cancel();
    _membersSub?.cancel();
    _borrowsSub?.cancel();
    _reservationsSub?.cancel();

    // BOOKS
    _booksSub = _db.collection('books').snapshots().listen(
      (snapshot) {
        books = snapshot.docs
            .map((d) => Book.fromMap(d.id, d.data()))
            .toList()
          ..sort(
            (a, b) => a.title.toLowerCase().compareTo(
                  b.title.toLowerCase(),
                ),
          );

        loading = false;
        notifyListeners();
      },
      onError: _onStreamError,
    );

    if (isLibrarian) {
      // ALL MEMBERS
      _membersSub = _db.collection('members').snapshots().listen(
        (snapshot) {
          members = snapshot.docs
              .map((d) => LibraryMember.fromMap(d.id, d.data()))
              .toList();

          notifyListeners();
        },
        onError: _onStreamError,
      );

      // ALL BORROW RECORDS
      _borrowsSub = _db.collection('borrowRecords').snapshots().listen(
        (snapshot) {
          borrows = snapshot.docs
              .map((d) => BorrowRecord.fromMap(d.id, d.data()))
              .toList();

          notifyListeners();
        },
        onError: _onStreamError,
      );

      // ALL RESERVATIONS
      _reservationsSub =
          _db.collection('reservations').snapshots().listen(
        (snapshot) {
          reservations = snapshot.docs.map((d) {
            final data = d.data();

            return '${data['bookTitle'] ?? 'Book'} — '
                '${data['status'] ?? 'Pending'}';
          }).toList();

          notifyListeners();
        },
        onError: _onStreamError,
      );
    } else {
      // MEMBER BORROW RECORDS
      _borrowsSub = _db
          .collection('borrowRecords')
          .where('memberId', isEqualTo: uid)
          .snapshots()
          .listen(
        (snapshot) {
          borrows = snapshot.docs
              .map((d) => BorrowRecord.fromMap(d.id, d.data()))
              .toList();

          notifyListeners();
        },
        onError: _onStreamError,
      );

      // MEMBER RESERVATIONS
      _reservationsSub = _db
          .collection('reservations')
          .where('memberId', isEqualTo: uid)
          .snapshots()
          .listen(
        (snapshot) {
          reservations = snapshot.docs.map((d) {
            final data = d.data();

            return '${data['bookTitle'] ?? 'Book'} — '
                '${data['status'] ?? 'Pending'}';
          }).toList();

          notifyListeners();
        },
        onError: _onStreamError,
      );
    }
  }

  // --------------------------------------------------
  // ERROR HANDLING
  // --------------------------------------------------

  void _onStreamError(Object error) {
    loading = false;
    loadError = error.toString();
    notifyListeners();
  }

  // --------------------------------------------------
  // DASHBOARD CALCULATIONS
  // --------------------------------------------------

  List<BorrowRecord> get activeBorrows {
    return borrows.where((b) => !b.isReturned).toList();
  }

  List<BorrowRecord> get overdueBorrows {
    return activeBorrows.where((b) => b.isOverdue).toList();
  }

  int get totalOutstandingFines {
    return borrows.fold<int>(
      0,
      (total, b) => total + b.outstandingFine,
    );
  }

  int get totalOverdueBooks => overdueBorrows.length;

  int get dueSoonCount {
    return activeBorrows.where((b) {
      return !b.isOverdue && b.daysRemaining <= 7;
    }).length;
  }

  // --------------------------------------------------
  // ADD BOOK
  // --------------------------------------------------

  Future<void> addBook(Book book) async {
    _requireLibrarian();

    final snapshot = await _db.collection('books').get();

    if (snapshot.docs.length >= maximumBooks) {
      throw StateError('Maximum limit of 100 books reached.');
    }

    await _db.collection('books').add(book.toMap());
  }

  // --------------------------------------------------
  // UPDATE BOOK
  // --------------------------------------------------

  Future<void> updateBook(Book book) async {
    _requireLibrarian();

    await _db.collection('books').doc(book.id).update(
      book.toMap(),
    );
  }

  // --------------------------------------------------
  // DELETE BOOK
  // --------------------------------------------------

  Future<void> deleteBook(String id) async {
    _requireLibrarian();

    final active = borrows.any(
      (b) => b.bookId == id && !b.isReturned,
    );

    if (active) {
      throw StateError(
        'Cannot delete a book with an active borrowing record.',
      );
    }

    await _db.collection('books').doc(id).delete();
  }

  // --------------------------------------------------
  // SEED DEMO BOOKS UP TO 100
  // --------------------------------------------------

  Future<int> seedDemoBooksTo100() async {
    _requireLibrarian();

    final snapshot = await _db
        .collection('books')
        .get(const GetOptions(source: Source.server));

    final existingCount = snapshot.docs.length;

    if (existingCount >= maximumBooks) {
      return 0;
    }

    final remaining = maximumBooks - existingCount;

    final authors = [
      'Robert C. Martin',
      'Andrew S. Tanenbaum',
      'Thomas H. Cormen',
      'Ian Sommerville',
      'Herbert Schildt',
      'Brian W. Kernighan',
      'Martin Fowler',
      'Joshua Bloch',
      'Donald Knuth',
      'James Gosling',
    ];

    final categories = [
      'Computer Science',
      'Software Engineering',
      'Programming',
      'Database Systems',
      'Artificial Intelligence',
    ];

    final batch = _db.batch();

    for (int i = 0; i < remaining; i++) {
      final number = existingCount + i + 1;

      final bookRef = _db.collection('books').doc();

      final book = Book(
        id: '',
        title: 'Sample Library Book $number',
        author: authors[i % authors.length],
        isbn: 'AU-DEMO-${number.toString().padLeft(4, '0')}',
        category: categories[i % categories.length],
        description:
            'A sample reference book for Air University, Kamra Campus.',
        totalCopies: 1,
        availableCopies: 1,
      );

      batch.set(bookRef, book.toMap());
    }

    await batch.commit();

    return remaining;
  }

  // --------------------------------------------------
  // ADD MEMBER
  // --------------------------------------------------

  Future<void> addMember(LibraryMember member) async {
    _requireLibrarian();

    await _db.collection('members').add(
      member.toMap(),
    );
  }

  // --------------------------------------------------
  // ISSUE BOOK
  // --------------------------------------------------

  Future<void> issueBook({
    required String bookId,
    required String bookTitle,
    required String memberId,
    required String memberName,
    DateTime? dueDate,
  }) async {
    _requireLibrarian();

    if (memberId.trim().isEmpty ||
        memberName.trim().isEmpty) {
      throw StateError('Member details are required.');
    }

    final bookRef = _db.collection('books').doc(bookId);
    final borrowRef = _db.collection('borrowRecords').doc();

    final issueDate = DateTime.now();

    final selectedDueDate = dueDate ??
        issueDate.add(
          const Duration(days: defaultLoanDays),
        );

    if (!selectedDueDate.isAfter(issueDate)) {
      throw StateError('Due date must be after the issue date.');
    }

    await _db.runTransaction((transaction) async {
      final bookSnapshot = await transaction.get(bookRef);

      if (!bookSnapshot.exists) {
        throw StateError('Book does not exist.');
      }

      final data = bookSnapshot.data()!;

      final available =
          (data['availableCopies'] as num?)?.toInt() ?? 0;

      if (available <= 0) {
        throw StateError('No available copies of this book.');
      }

      transaction.update(bookRef, {
        'availableCopies': available - 1,
      });

      transaction.set(borrowRef, {
        'memberId': memberId.trim(),
        'memberName': memberName.trim(),
        'bookId': bookId,
        'bookTitle': bookTitle,
        'issuedAt': Timestamp.fromDate(issueDate),
        'dueDate': Timestamp.fromDate(selectedDueDate),
        'status': 'Issued',
        'returnedAt': null,
        'fineAmount': 0,
        'finePaid': false,
      });
    });
  }

  // --------------------------------------------------
  // RETURN BOOK
  // --------------------------------------------------

  Future<void> returnBook(String borrowId) async {
    _requireLibrarian();

    final borrowRef =
        _db.collection('borrowRecords').doc(borrowId);

    await _db.runTransaction((transaction) async {
      final borrowSnapshot = await transaction.get(borrowRef);

      if (!borrowSnapshot.exists) {
        throw StateError('Borrowing record not found.');
      }

      final data = borrowSnapshot.data()!;

      if ((data['status'] ?? '').toString().toLowerCase() ==
          'returned') {
        throw StateError('This book has already been returned.');
      }

      final bookId = (data['bookId'] ?? '').toString();

      if (bookId.isEmpty) {
        throw StateError('Book ID is missing.');
      }

      final bookRef = _db.collection('books').doc(bookId);

      final bookSnapshot = await transaction.get(bookRef);

      if (!bookSnapshot.exists) {
        throw StateError('Book record not found.');
      }

      final now = DateTime.now();

      final rawDue = data['dueDate'];

      DateTime dueDate;

      if (rawDue is Timestamp) {
        dueDate = rawDue.toDate();
      } else if (rawDue is DateTime) {
        dueDate = rawDue;
      } else {
        throw StateError('Invalid due date.');
      }

      final due = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
      );

      final returnedDay = DateTime(
        now.year,
        now.month,
        now.day,
      );

      final overdueDays = returnedDay.difference(due).inDays;

      final fine = overdueDays > 0
          ? overdueDays * finePerDay
          : 0;

      final bookData = bookSnapshot.data()!;

      final available =
          (bookData['availableCopies'] as num?)?.toInt() ?? 0;

      final total =
          (bookData['totalCopies'] as num?)?.toInt() ?? 0;

      transaction.update(bookRef, {
        'availableCopies': (available + 1).clamp(0, total),
      });

      transaction.update(borrowRef, {
        'status': 'Returned',
        'returnedAt': Timestamp.fromDate(now),
        'fineAmount': fine,
        'finePaid': fine == 0,
      });
    });
  }

  // --------------------------------------------------
  // MARK FINE AS PAID
  // --------------------------------------------------

  Future<void> markFinePaid(String borrowId) async {
    _requireLibrarian();

    final ref =
        _db.collection('borrowRecords').doc(borrowId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        throw StateError('Borrowing record not found.');
      }

      final data = snapshot.data()!;

      if (data['finePaid'] == true) {
        throw StateError('Fine has already been paid.');
      }

      final record = BorrowRecord.fromMap(
        snapshot.id,
        data,
      );

      final amount = record.currentFine;

      if (amount <= 0) {
        throw StateError('There is no outstanding fine.');
      }

      transaction.update(ref, {
        'fineAmount': amount,
        'finePaid': true,
        'finePaidAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // --------------------------------------------------
  // RESERVE BOOK
  // --------------------------------------------------

  Future<void> reserveBook(Book book) async {
    if (isLibrarian) {
      throw StateError('Only members can request a book.');
    }

    if (uid.isEmpty) {
      throw StateError('Please log in first.');
    }

    await _db.collection('reservations').add({
      'memberId': uid,
      'memberName': userName,
      'memberEmail': userEmail,
      'bookId': book.id,
      'bookTitle': book.title,
      'requestedAt': FieldValue.serverTimestamp(),
      'status': 'pending',
      'read': false,
    });
  }

  // --------------------------------------------------
  // PERMISSION
  // --------------------------------------------------

  void _requireLibrarian() {
    if (!isLibrarian) {
      throw StateError(
        'This action is available to librarians only.',
      );
    }
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> clearUser() async {
    await _booksSub?.cancel();
    await _membersSub?.cancel();
    await _borrowsSub?.cancel();
    await _reservationsSub?.cancel();

    _configuredUid = null;

    uid = '';
    userName = '';
    userEmail = '';

    isLibrarian = false;
    loading = false;
    loadError = null;

    books = [];
    members = [];
    borrows = [];
    reservations = [];

    notifyListeners();
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _booksSub?.cancel();
    _membersSub?.cancel();
    _borrowsSub?.cancel();
    _reservationsSub?.cancel();

    super.dispose();
  }
}
