import 'package:cloud_firestore/cloud_firestore.dart';

class BorrowRecord {
  final String id;
  final String memberId;
  final String memberName;
  final String bookId;
  final String bookTitle;
  final DateTime issueDate;
  final DateTime dueDate;
  final String status;
  final DateTime? returnedAt;
  final int fineAmount;
  final bool finePaid;

  static const int finePerDay = 20;

  BorrowRecord({
    required this.id,
    required this.memberName,
    required this.bookTitle,
    required this.issueDate,
    required this.dueDate,
    required this.status,
    this.memberId = '',
    this.bookId = '',
    this.returnedAt,
    this.fineAmount = 0,
    this.finePaid = false,
  });

  factory BorrowRecord.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    DateTime readDate(dynamic value, DateTime fallback) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? fallback;
      }
      return fallback;
    }

    final now = DateTime.now();

    return BorrowRecord(
      id: id,
      memberId: (data['memberId'] ?? '').toString(),
      memberName: (data['memberName'] ?? 'Unknown').toString(),
      bookId: (data['bookId'] ?? '').toString(),
      bookTitle: (data['bookTitle'] ?? 'Unknown book').toString(),
      issueDate: readDate(
        data['issuedAt'] ?? data['issueDate'],
        now,
      ),
      dueDate: readDate(
        data['dueDate'],
        now.add(const Duration(days: 14)),
      ),
      status: (data['status'] ?? 'Issued').toString(),
      returnedAt: data['returnedAt'] == null
          ? null
          : readDate(data['returnedAt'], now),
      fineAmount: (data['fineAmount'] as num?)?.toInt() ?? 0,
      finePaid: data['finePaid'] == true,
    );
  }

  bool get isReturned => status.toLowerCase() == 'returned';

  int get overdueDays {
    final endDate = isReturned && returnedAt != null
        ? returnedAt!
        : DateTime.now();

    final due = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    final end = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    );

    final days = end.difference(due).inDays;
    return days > 0 ? days : 0;
  }

  bool get isOverdue => !isReturned && overdueDays > 0;

  int get currentFine {
    if (finePaid) return 0;

    if (isReturned) return fineAmount;

    return overdueDays * finePerDay;
  }

  int get outstandingFine => currentFine;

  int get daysRemaining {
    if (isReturned) return 0;

    final today = DateTime.now();

    final due = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    final current = DateTime(
      today.year,
      today.month,
      today.day,
    );

    final days = due.difference(current).inDays;

    return days > 0 ? days : 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'issuedAt': Timestamp.fromDate(issueDate),
      'dueDate': Timestamp.fromDate(dueDate),
      'status': status,
      'returnedAt': returnedAt == null
          ? null
          : Timestamp.fromDate(returnedAt!),
      'fineAmount': fineAmount,
      'finePaid': finePaid,
    };
  }
}