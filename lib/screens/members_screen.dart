import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/library_member.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});
  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final p = context.watch<LibraryProvider>();
    final items = p.members.where((m) => '${m.name} ${m.studentId} ${m.email}'.toLowerCase().contains(query.toLowerCase())).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.all(14), child: TextField(
        onChanged: (v) => setState(() => query = v),
        decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search members'),
      )),
      Expanded(child: items.isEmpty ? const EmptyState('No members found.') : ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final m = items[i];
          return Card(child: ListTile(
            leading: CircleAvatar(backgroundColor: AppColors.sage.withOpacity(.3),
              child: Text(m.name.substring(0, 1), style: const TextStyle(color: AppColors.forest))),
            title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${m.studentId} • ${m.email}'),
            trailing: Text(m.status, style: const TextStyle(color: AppColors.forest, fontSize: 12)),
          ));
        },
      )),
      Padding(padding: const EdgeInsets.all(14), child: SizedBox(width: double.infinity,
        child: ElevatedButton.icon(onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AddMemberScreen())),
          icon: const Icon(Icons.person_add_alt_1), label: const Text('Add member')))),
    ]);
  }
}

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});
  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final name = TextEditingController(), email = TextEditingController(), sid = TextEditingController();
  @override
  void dispose() { name.dispose(); email.dispose(); sid.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add member')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')),
      const SizedBox(height: 12),
      TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
      const SizedBox(height: 12),
      TextField(controller: sid, decoration: const InputDecoration(labelText: 'Student ID')),
      const SizedBox(height: 20),
      ElevatedButton(onPressed: () async {
        if (name.text.trim().isEmpty || email.text.trim().isEmpty || sid.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complete all fields.')));
          return;
        }
        try {
          await context.read<LibraryProvider>().addMember(LibraryMember(
            id: '', name: name.text.trim(), email: email.text.trim(), studentId: sid.text.trim()));
          if (context.mounted) Navigator.pop(context);
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save member: $e')));
        }
      }, child: const Text('Save member')),
    ]),
  );
}
