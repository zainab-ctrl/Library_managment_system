
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../theme/app_theme.dart';

import 'dashboard_screen.dart';
import 'books_screen.dart';
import 'members_screen.dart';
import 'activity_screens.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<LibraryProvider>().isLibrarian;

    final pages = admin
        ? [
            const DashboardScreen(),
            const BooksScreen(),
            const MembersScreen(),
            const ActivityScreen(),
            const ProfileScreen(),
          ]
        : [
            DashboardScreen(
              onNavigate: (v) {
                setState(() {
                  index = v;
                });
              },
            ),
            const BooksScreen(),
            const ActivityScreen(),
            const ProfileScreen(),
          ];

    final destinations = admin
        ? const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              label: 'Books',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              label: 'Members',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              label: 'Activity',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              label: 'Browse',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              label: 'My Loans',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ];

    if (index >= pages.length) {
      index = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AU Library'),
        actions: [
          if (admin)
            const LibrarianNotificationsButton(),

          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                admin ? 'LIBRARIAN' : 'MEMBER',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  color: AppColors.forest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),

      body: IndexedStack(
        index: index,
        children: pages,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) {
          setState(() {
            index = v;
          });
        },
        destinations: destinations,
      ),
    );
  }
}

// LIBRARIAN NOTIFICATIONS

class LibrarianNotificationsButton extends StatelessWidget {
  const LibrarianNotificationsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reservations')
          .where('status', isEqualTo: 'pending')
          .snapshots(),

      builder: (context, snapshot) {
        final count = snapshot.data?.docs.length ?? 0;

        return IconButton(
          tooltip: 'Book requests',
          onPressed: () => _showRequests(context),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_outlined,
                size: 27,
              ),
              if (count > 0)
                Positioned(
                  right: -7,
                  top: -5,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 19,
                      minHeight: 19,
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showRequests(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.notifications_active_outlined),
              SizedBox(width: 10),
              Text('Book Requests'),
            ],
          ),
          content: SizedBox(
            width: 450,
            height: 420,
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('reservations')
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load requests.'),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final requests = snapshot.data?.docs ?? [];

                if (requests.isEmpty) {
                  return const Center(
                    child: Text('No new book requests.'),
                  );
                }

                return ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, i) {
                    final doc = requests[i];
                    final data = doc.data();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['bookTitle'] ?? 'Unknown book',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Member: ${data['memberName'] ?? 'Unknown'}',
                            ),

                            Text(
                              'Member ID: ${data['memberId'] ?? '-'}',
                            ),

                            Text(
                              'Email: ${data['memberEmail'] ?? '-'}',
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      try {
                                        await doc.reference.update({
                                          'status': 'approved',
                                          'reviewedAt':
                                              FieldValue.serverTimestamp(),
                                          'reviewedBy': context
                                              .read<LibraryProvider>()
                                              .uid,
                                        });

                                        if (dialogContext.mounted) {
                                          Navigator.pop(dialogContext);
                                        }
                                      } catch (e) {
                                        if (dialogContext.mounted) {
                                          ScaffoldMessenger.of(
                                            dialogContext,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Approval failed: $e',
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Approve'),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      try {
                                        await doc.reference.update({
                                          'status': 'rejected',
                                          'reviewedAt':
                                              FieldValue.serverTimestamp(),
                                          'reviewedBy': context
                                              .read<LibraryProvider>()
                                              .uid,
                                        });

                                        if (dialogContext.mounted) {
                                          Navigator.pop(dialogContext);
                                        }
                                      } catch (e) {
                                        if (dialogContext.mounted) {
                                          ScaffoldMessenger.of(
                                            dialogContext,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Rejection failed: $e',
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Reject'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
