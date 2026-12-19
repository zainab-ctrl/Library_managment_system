import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _librarian = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = AuthService.instance.pendingError;
    AuthService.instance.pendingError = null;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await AuthService.instance.signIn(
        email: _email.text,
        password: _password.text,
        expectedRole: _librarian ? 'librarian' : 'member',
      );
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.instance.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  height: 58, width: 58,
                  decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(17)),
                  child: const Icon(Icons.local_library_rounded, color: Colors.white, size: 31),
                ),
                const SizedBox(height: 26),
                const Text('AIR UNIVERSITY  •  KAMRA CAMPUS',
                  style: TextStyle(color: AppColors.forest, fontSize: 11, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                const Text('Your library,\nyour learning space.',
                  style: TextStyle(fontSize: 32, height: 1.12, fontWeight: FontWeight.w800, color: AppColors.charcoal)),
                const SizedBox(height: 9),
                const Text('Sign in to continue to the Library Management System.',
                  style: TextStyle(color: AppColors.muted, height: 1.5)),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: const Color(0xFFECEFEA), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    _roleChoice('Member', Icons.person_outline, false),
                    _roleChoice('Librarian', Icons.admin_panel_settings_outlined, true),
                  ]),
                ),
                const SizedBox(height: 22),
                Form(
                  key: _formKey,
                  child: Column(children: [
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'University email', prefixIcon: Icon(Icons.email_outlined)),
                      validator: (v) => v == null || !v.trim().contains('@') ? 'Enter a valid email address.' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: !_showPassword,
                      onFieldSubmitted: (_) => _signIn(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _showPassword = !_showPassword),
                          icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Enter your password.' : null,
                    ),
                  ]),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFFFEEEE), borderRadius: BorderRadius.circular(10)),
                    child: Text(_error!, style: const TextStyle(color: AppColors.red)),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 52,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _signIn,
                    child: _busy
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Sign in as ${_librarian ? 'Librarian' : 'Member'}'),
                  ),
                ),
                if (!_librarian) ...[
                  const SizedBox(height: 14),
                  Center(child: TextButton(
                    onPressed: _busy ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberRegistrationScreen())),
                    child: const Text('New member? Create an account'),
                  )),
                ],
                const SizedBox(height: 26),
                const Divider(color: AppColors.border),
                const SizedBox(height: 12),
                const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.verified_user_outlined, size: 15, color: AppColors.muted),
                  SizedBox(width: 7),
                  Text('Secure sign-in powered by Firebase', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleChoice(String label, IconData icon, bool librarian) {
    final selected = _librarian == librarian;
    return Expanded(child: InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: _busy ? null : () => setState(() { _librarian = librarian; _error = null; }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? AppColors.forest : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 18, color: selected ? Colors.white : AppColors.muted),
          const SizedBox(width: 7),
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.muted)),
        ]),
      ),
    ));
  }
}

class MemberRegistrationScreen extends StatefulWidget {
  const MemberRegistrationScreen({super.key});
  @override
  State<MemberRegistrationScreen> createState() => _MemberRegistrationScreenState();
}

class _MemberRegistrationScreenState extends State<MemberRegistrationScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _memberId = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _visible = false;
  String? _error;

  @override
  void dispose() { _name.dispose(); _email.dispose(); _memberId.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _register() async {
    if (!_key.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await AuthService.instance.registerMember(
        fullName: _name.text, email: _email.text,
        password: _password.text, memberId: _memberId.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.instance.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Member registration')),
    body: Form(key: _key, child: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text('Create your member account', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('Register with your university details to access library services.', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 24),
        _field(_name, 'Full name', Icons.person_outline),
        const SizedBox(height: 13),
        _field(_memberId, 'Student / Member ID', Icons.badge_outlined),
        const SizedBox(height: 13),
        _field(_email, 'Email address', Icons.email_outlined, type: TextInputType.emailAddress),
        const SizedBox(height: 13),
        TextFormField(
          controller: _password, obscureText: !_visible,
          decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(onPressed: () => setState(() => _visible = !_visible), icon: Icon(_visible ? Icons.visibility_off : Icons.visibility))),
          validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters.' : null,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: AppColors.red)),
        ],
        const SizedBox(height: 22),
        SizedBox(height: 50, child: ElevatedButton(
          onPressed: _busy ? null : _register,
          child: _busy ? const CircularProgressIndicator(color: Colors.white) : const Text('Create member account'),
        )),
        const SizedBox(height: 10),
        const Text('Librarian accounts are created by the system administrator.', textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
    )),
  );

  Widget _field(TextEditingController c, String label, IconData icon, {TextInputType type = TextInputType.text}) =>
    TextFormField(controller: c, keyboardType: type,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: (v) => v == null || v.trim().isEmpty ? 'Please enter $label.' : null);
}