
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/library_provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../home_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _profileUid;
  Future<Map<String, dynamic>>? _profileFuture;

  Future<Map<String, dynamic>> _loadProfile(User user) async {
    final data = await AuthService.instance.loadProfile(user.uid);

    final role = (data['role'] ?? '').toString().toLowerCase().trim();
    final status = (data['status'] ?? 'active')
        .toString()
        .toLowerCase()
        .trim();

    if (role != 'member' && role != 'librarian') {
      throw Exception('Invalid account role: $role');
    }

    if (status != 'active') {
      throw Exception('Your library account is not active.');
    }

    if (!mounted) {
      throw Exception('Application is no longer active.');
    }

    // Configure the provider BEFORE opening HomeShell.
    context.read<LibraryProvider>().configureUser(
      uid: user.uid,
      role: role,
      name: (data['fullName'] ??
          user.displayName ??
          'Library User')
          .toString(),
      email: user.email ?? '',
    );

    return data;
  }

  Future<Map<String, dynamic>> _getProfileFuture(User user) {
    if (_profileUid != user.uid || _profileFuture == null) {
      _profileUid = user.uid;
      _profileFuture = _loadProfile(user);
    }

    return _profileFuture!;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _StatusScreen(
            message: 'Connecting to your library...',
          );
        }

        final user = authSnapshot.data;

        if (user == null) {
          _profileUid = null;
          _profileFuture = null;
          return const LoginScreen();
        }

        return FutureBuilder<Map<String, dynamic>>(
          future: _getProfileFuture(user),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const _StatusScreen(
                message: 'Loading your account...',
              );
            }

            if (profileSnapshot.hasError ||
                !profileSnapshot.hasData) {
              final error = profileSnapshot.error ??
                  'Your account profile could not be loaded.';

              return _ProfileError(
                message: error.toString(),
              );
            }

            // The role is now configured in LibraryProvider.
            return const HomeShell();
          },
        );
      },
    );
  }
}

class _StatusScreen extends StatelessWidget {
  final String message;

  const _StatusScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppColors.forest,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileError extends StatelessWidget {
  final String message;

  const _ProfileError({required this.message});

  Future<void> _backToLogin(BuildContext context) async {
    await context.read<LibraryProvider>().clearUser();
    await AuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 54,
                color: AppColors.forest,
              ),
              const SizedBox(height: 16),
              const Text(
                'Account setup required',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _backToLogin(context),
                child: const Text('Back to login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
