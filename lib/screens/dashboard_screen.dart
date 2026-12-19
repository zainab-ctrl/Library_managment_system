
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../widgets/common.dart';
import '../theme/app_theme.dart';

import 'books_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const DashboardScreen({
    super.key,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LibraryProvider>();
    final admin = p.isLibrarian;

    final activeBorrows = p.activeBorrows;

    final overdue = p.overdueBorrows;

    final outstandingFines = p.totalOutstandingFines;

    final dueSoon = p.dueSoonCount;

    final availableCopies = p.books.fold<int>(
      0,
      (total, book) => total + book.availableCopies,
    );

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          admin
              ? 'Good morning, Librarian'
              : 'Welcome to your library',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.charcoal,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Air University, Kamra Campus',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 22),

        if (p.loading)
          const LinearProgressIndicator(),

        if (p.loadError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Could not load library data: ${p.loadError}',
              style: const TextStyle(
                color: AppColors.red,
                fontSize: 12,
              ),
            ),
          ),

        SectionTitle(
          admin ? 'Library overview' : 'Your activity',
        ),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.45,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: admin
              ? [
                  StatTile(
                    label: 'Total titles',
                    value: '${p.books.length}',
                    icon: Icons.menu_book,
                    onTap: () => onNavigate?.call(1),
                  ),

                  StatTile(
                    label: 'Members',
                    value: '${p.members.length}',
                    icon: Icons.people_outline,
                    onTap: () => onNavigate?.call(2),
                  ),

                  StatTile(
                    label: 'Issued books',
                    value: '${activeBorrows.length}',
                    icon: Icons.assignment_outlined,
                    onTap: () => onNavigate?.call(3),
                  ),

                  StatTile(
                    label: 'Overdue books',
                    value: '${overdue.length}',
                    icon: Icons.warning_amber,
                    onTap: () => onNavigate?.call(3),
                  ),

                  StatTile(
                    label: 'Outstanding fines',
                    value: 'Rs. $outstandingFines',
                    icon: Icons.payments_outlined,
                    onTap: () => onNavigate?.call(3),
                  ),

                  StatTile(
                    label: 'Available copies',
                    value: '$availableCopies',
                    icon: Icons.check_circle_outline,
                    onTap: () => onNavigate?.call(1),
                  ),
                ]
              : [
                  StatTile(
                    label: 'Borrowed books',
                    value: '${activeBorrows.length}',
                    icon: Icons.menu_book,
                    onTap: () => onNavigate?.call(2),
                  ),

                  StatTile(
                    label: 'Reservations',
                    value: '${p.reservations.length}',
                    icon: Icons.bookmark_outline,
                    onTap: () => onNavigate?.call(2),
                  ),

                  StatTile(
                    label: 'Outstanding fines',
                    value: 'Rs. $outstandingFines',
                    icon: Icons.payments_outlined,
                    onTap: () => onNavigate?.call(2),
                  ),

                  StatTile(
                    label: 'Due soon',
                    value: '$dueSoon',
                    icon: Icons.event_available_outlined,
                    onTap: () => onNavigate?.call(2),
                  ),
                ],
        ),

        const SizedBox(height: 28),

        if (!admin && overdue.isNotEmpty)
          Card(
            color: Colors.red.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You have ${overdue.length} overdue book(s). '
                      'Your fine is Rs. $outstandingFines.',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (admin && overdue.isNotEmpty)
          Card(
            color: Colors.orange.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                '${overdue.length} books are overdue. '
                'Total outstanding fines: Rs. $outstandingFines.',
                style: const TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: SectionTitle(
                'Recently added books',
              ),
            ),
            TextButton(
              onPressed: () => onNavigate?.call(1),
              child: const Text('View all'),
            ),
          ],
        ),

        if (p.books.isEmpty)
          const EmptyState('No books available yet.')
        else
          ...p.books.take(5).map(
            (book) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailsScreen(
                        book: book,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 62,
                        decoration: BoxDecoration(
                          color: AppColors.sage.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          size: 28,
                          color: AppColors.forest,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.charcoal,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              book.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),

                            const SizedBox(height: 7),

                            Text(
                              book.category,
                              style: const TextStyle(
                                color: AppColors.forest,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      Column(
                        children: [
                          Text(
                            '${book.availableCopies}/${book.totalCopies}',
                            style: const TextStyle(
                              color: AppColors.forest,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            'Available',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 5),

                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        const SizedBox(height: 20),

        SectionTitle('Quick actions'),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onNavigate?.call(1),
                icon: const Icon(Icons.search),
                label: const Text('Browse books'),
              ),
            ),

            if (admin) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onNavigate?.call(2),
                  icon: const Icon(Icons.people_outline),
                  label: const Text('Members'),
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}
