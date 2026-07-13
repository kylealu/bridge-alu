import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/widgets.dart';
import '../../models/app_user.dart';
import '../../repositories/auth_repository.dart';

class EditProfileScreen extends StatefulWidget {
  final AppUser user;
  const EditProfileScreen({super.key, required this.user});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _name = TextEditingController(text: widget.user.name);
  late final _bio = TextEditingController(text: widget.user.bio);
  late final _skills = TextEditingController(text: widget.user.skills.join(', '));
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _skills.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final updated = widget.user.copyWith(
      name: _name.text.trim(),
      bio: _bio.text.trim(),
      skills: _skills.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
    );
    // Write through the repository. Because AuthCubit streams the user doc, the
    // profile screen updates the instant this save lands.
    await context.read<AuthRepository>().updateProfile(updated);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              RoundedInput(label: 'Name', controller: _name, icon: Icons.person_outline),
              const SizedBox(height: 16),
              RoundedInput(label: 'Bio', controller: _bio, icon: Icons.info_outline, maxLines: 3),
              const SizedBox(height: 16),
              RoundedInput(
                  label: 'Skills (comma separated)', controller: _skills, icon: Icons.psychology_outlined),
              const SizedBox(height: 28),
              PillButton(label: 'Save', loading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
