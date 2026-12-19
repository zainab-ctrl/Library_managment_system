import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../models/borrow_record.dart';
import '../theme/app_theme.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LibraryProvider>();

    final records = [...p.borrows]
      ..sort((a, b) => b.issueDate.compareTo(a.issueDate));

    final outstanding = p.totalOutstandingFines;

    return Column(
      children: [
        // SUMMARY
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Active',
                  value: '${p.activeBorrows.length}',
                  icon: Icons.menu_book,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  title: 'Overdue',
                  value: '${p.totalOverdueBooks}',
                  icon: Icons.warning_amber,
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  title: 'Fine',
                  value: 'Rs. $outstanding',
                  icon: Icons.payments,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ),

        // ISSUE BUTTON FOR LIBRARIAN
        if (p.isLibrarian)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showIssueDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Issue a book'),
              ),
            ),
          ),

        // RECORDS
        Expanded(
          child: records.isEmpty
              ? const Center(
                  child: Text('No borrowing records found.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    return _BorrowCard(
                      record: records[index],
                      librarian: p.isLibrarian,
                      formatDate: formatDate,
                    );
                  },
                ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // ISSUE BOOK DIALOG
  // --------------------------------------------------

  Future<void> _showIssueDialog(BuildContext context) async {
    final p = context.read<LibraryProvider>();

    final availableBooks = p.books
        .where((book) => book.availableCopies > 0)
        .toList();

    if (availableBooks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No available books to issue.'),
        ),
      );
      return;
    }

    final memberIdController = TextEditingController();
    final memberNameController = TextEditingController();

    String? selectedBookId;

    DateTime dueDate = DateTime.now().add(
      const Duration(days: LibraryProvider.defaultLoanDays),
    );

    bool submitting = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Issue a book'),

                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedBookId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select book',
                        ),
                        items: availableBooks.map((book) {
                          return DropdownMenuItem<String>(
                            value: book.id,
                            child: Text(
                              '${book.title} '
                              '(${book.availableCopies} available)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: submitting
                            ? null
                            : (value) {
                                setDialogState(() {
                                  selectedBookId = value;
                                });
                              },
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: memberIdController,
                        decoration: const InputDecoration(
                          labelText: 'Member ID',
                          hintText: 'Firestore member document ID',
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: memberNameController,
                        decoration: const InputDecoration(
                          labelText: 'Member name',
                        ),
                      ),

                      const SizedBox(height: 18),

                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Due date'),
                        subtitle: Text(
                          '${dueDate.day}/${dueDate.month}/${dueDate.year}',
                        ),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: submitting
                            ? null
                            : () async {
                                final selected = await showDatePicker(
                                  context: context,
                                  initialDate: dueDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365),
                                  ),
                                );

                                if (selected != null) {
                                  setDialogState(() {
                                    dueDate = selected;
                                  });
                                }
                              },
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Standard loan period: 14 days.\n'
                        'Late fine: PKR 20 per day.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),

                actions: [
                  TextButton(
                    onPressed: submitting
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),

                  ElevatedButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            final bookId = selectedBookId;
                            final memberId =
                                memberIdController.text.trim();
                            final memberName =
                                memberNameController.text.trim();

                            if (bookId == null ||
                                memberId.isEmpty ||
                                memberName.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please complete all fields.',
                                  ),
                                ),
                              );
                              return;
                            }

                            final book = availableBooks.firstWhere(
                              (b) => b.id == bookId,
                            );

                            setDialogState(() {
                              submitting = true;
                            });

                            try {
                              await p.issueBook(
                                bookId: book.id,
                                bookTitle: book.title,
                                memberId: memberId,
                                memberName: memberName,
                                dueDate: dueDate,
                              );

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Book issued successfully.',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!dialogContext.mounted) return;

                              setDialogState(() {
                                submitting = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: $e'),
                                ),
                              );
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Issue book'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      memberIdController.dispose();
      memberNameController.dispose();
    }
  }
}

// --------------------------------------------------
// SUMMARY CARD
// --------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 5,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 7),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// BORROW RECORD CARD
// --------------------------------------------------

class _BorrowCard extends StatelessWidget {
  final BorrowRecord record;
  final bool librarian;
  final String Function(DateTime) formatDate;

  const _BorrowCard({
    required this.record,
    required this.librarian,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final overdue = record.isOverdue;
    final returned = record.isReturned;
    final fine = record.currentFine;

    final statusColor = returned
        ? Colors.green
        : overdue
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BOOK INFORMATION
            Row(
              children: [
                const Icon(
                  Icons.menu_book,
                  color: AppColors.forest,
                  size: 30,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.bookTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      if (librarian)
                        Text(
                          'Member: ${record.memberName}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    returned
                        ? 'Returned'
                        : overdue
                            ? 'Overdue'
                            : 'Issued',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            _info('Issue date', formatDate(record.issueDate)),

            _info('Due date', formatDate(record.dueDate)),

            if (returned && record.returnedAt != null)
              _info(
                'Return date',
                formatDate(record.returnedAt!),
              ),

            if (!returned && overdue)
              _info(
                'Overdue days',
                '${record.overdueDays} days',
                color: Colors.red,
              ),

            if (!returned && !overdue)
              _info(
                'Days remaining',
                '${record.daysRemaining} days',
                color: Colors.green,
              ),

            _info(
              'Fine',
              'PKR $fine',
              color: fine > 0 ? Colors.red : Colors.green,
            ),

            if (fine > 0)
              _info(
                'Fine status',
                record.finePaid ? 'Paid' : 'Unpaid',
                color: record.finePaid
                    ? Colors.green
                    : Colors.red,
              ),

            // RETURN BOOK
            if (librarian && !returned)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text('Return book'),
                            content: Text(
                              'Confirm return of "${record.bookTitle}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(
                                  dialogContext,
                                  false,
                                ),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(
                                  dialogContext,
                                  true,
                                ),
                                child: const Text('Confirm return'),
                              ),
                            ],
                          );
                        },
                      );

                      if (confirm != true || !context.mounted) {
                        return;
                      }

                      try {
                        await context
                            .read<LibraryProvider>()
                            .returnBook(record.id);

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Book returned successfully.',
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
                    icon: const Icon(Icons.assignment_return),
                    label: const Text('Return book'),
                  ),
                ),
              ),

            // MARK FINE AS PAID
            if (librarian &&
                returned &&
                fine > 0 &&
                !record.finePaid)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await context
                            .read<LibraryProvider>()
                            .markFinePaid(record.id);

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fine marked as paid.'),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
                    icon: const Icon(Icons.payments),
                    label: const Text('Mark fine as paid'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _info(
    String label,
    String value, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: color ?? AppColors.charcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}