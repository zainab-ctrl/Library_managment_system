import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final admin = provider.isLibrarian;
    return ListView(padding: const EdgeInsets.all(18), children: [
      CircleAvatar(radius: 38, backgroundColor: AppColors.sage.withOpacity(.3),
        child: Icon(admin ? Icons.admin_panel_settings_outlined : Icons.person_outline,
          size: 38, color: AppColors.forest)),
      const SizedBox(height: 12),
      Center(child: Text(provider.userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
      Center(child: Text(provider.userEmail, style: const TextStyle(color: AppColors.muted))),
      Center(child: Text(admin ? 'LIBRARIAN' : 'LIBRARY MEMBER',
        style: const TextStyle(color: AppColors.forest, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w800))),
      const Center(child: Text('Air University, Kamra Campus', style: TextStyle(color: AppColors.muted))),
      const SizedBox(height: 24),
      const Card(child: ListTile(leading: Icon(Icons.settings_outlined), title: Text('Settings'),
        subtitle: Text('Application preferences'))),
      const Card(child: ListTile(leading: Icon(Icons.info_outline), title: Text('About'),
        subtitle: Text('Library Management System • Air University Kamra Campus'))),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () async {
          await context.read<LibraryProvider>().clearUser();
          await AuthService.instance.signOut();
        },
        icon: const Icon(Icons.logout), label: const Text('Sign out'),
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
      ),
    ]);
  }
}
