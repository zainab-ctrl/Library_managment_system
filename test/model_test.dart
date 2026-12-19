import 'package:flutter_test/flutter_test.dart';
import 'package:air_university_library/models/book.dart';
import 'package:air_university_library/models/library_member.dart';
import 'package:air_university_library/models/borrow_record.dart';

void main() {
  group('Book model', () {
    const book = Book(
      id: 'b1',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      isbn: '9780132350884',
      category: 'Programming',
      description: 'Software craftsmanship',
      totalCopies: 5,
      availableCopies: 3,
    );

    test('converts book to map', () {
      final data = book.toMap();
      expect(data['title'], 'Clean Code');
      expect(data['author'], 'Robert C. Martin');
      expect(data['totalCopies'], 5);
      expect(data['availableCopies'], 3);
    });

    test('creates book from map', () {
      final result = Book.fromMap('b1', book.toMap());
      expect(result.id, 'b1');
      expect(result.title, 'Clean Code');
      expect(result.availableCopies, 3);
    });

    test('copyWith changes selected values and preserves other values', () {
      final result = book.copyWith(availableCopies: 2);
      expect(result.availableCopies, 2);
      expect(result.title, book.title);
      expect(result.id, book.id);
    });

    test('uses safe defaults for missing map values', () {
      final result = Book.fromMap('b2', {});
      expect(result.title, '');
      expect(result.totalCopies, 0);
      expect(result.availableCopies, 0);
    });
  });

  group('LibraryMember model', () {
    test('reads member information from map', () {
      final member = LibraryMember.fromMap('m1', {
        'name': 'Ali Khan',
        'email': 'ali@example.com',
        'studentId': 'AU247',
      });

      expect(member.id, 'm1');
      expect(member.name, 'Ali Khan');
      expect(member.email, 'ali@example.com');
      expect(member.studentId, 'AU247');
      expect(member.status, 'Active');
    });

    test('supports alternate fullName and memberId fields', () {
      final member = LibraryMember.fromMap('m2', {
        'fullName': 'Sara',
        'memberId': 'AU248',
      });

      expect(member.name, 'Sara');
      expect(member.studentId, 'AU248');
    });

    test('writes status in lowercase', () {
      const member = LibraryMember(
        id: 'm1',
        name: 'Ali',
        email: 'ali@example.com',
        studentId: 'AU247',
        status: 'Active',
      );

      expect(member.toMap()['status'], 'active');
    });
  });

  group('BorrowRecord model', () {
    test('reads borrow record from map', () {
      final record = BorrowRecord.fromMap('r1', {
        'memberId': 'm1',
        'memberName': 'Ali',
        'bookId': 'b1',
        'bookTitle': 'Clean Code',
        'issuedAt': '2026-12-01T00:00:00.000',
        'dueDate': '2026-12-15T00:00:00.000',
        'status': 'Issued',
        'fineAmount': 40,
        'finePaid': false,
      });

      expect(record.id, 'r1');
      expect(record.memberName, 'Ali');
      expect(record.bookTitle, 'Clean Code');
      expect(record.fineAmount, 40);
      expect(record.finePaid, isFalse);
      expect(record.isReturned, isFalse);
    });

    test('identifies returned records', () {
      final record = BorrowRecord(
        id: 'r2',
        memberName: 'Ali',
        bookTitle: 'Clean Code',
        issueDate: DateTime(2026, 12, 1),
        dueDate: DateTime(2026, 12, 15),
        status: 'Returned',
        returnedAt: DateTime(2026, 12, 16),
        fineAmount: 20,
      );

      expect(record.isReturned, isTrue);
      expect(record.currentFine, 20);
    });

    test('paid fine has zero outstanding amount', () {
      final record = BorrowRecord(
        id: 'r3',
        memberName: 'Ali',
        bookTitle: 'Clean Code',
        issueDate: DateTime(2026, 12, 1),
        dueDate: DateTime(2026, 12, 15),
        status: 'Returned',
        fineAmount: 40,
        finePaid: true,
      );

      expect(record.currentFine, 0);
      expect(record.outstandingFine, 0);
    });
  });
}
