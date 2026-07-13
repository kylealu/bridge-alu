import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/app_user.dart';
import '../../models/startup.dart';
import '../../repositories/startup_repository.dart';

class CreateStartupScreen extends StatefulWidget {
  final AppUser user;
  const CreateStartupScreen({super.key, required this.user});
  @override
  State<CreateStartupScreen> createState() => _CreateStartupScreenState();
}

class _CreateStartupScreenState extends State<CreateStartupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _website = TextEditingController();
  String _category = 'Design';
  bool _saving = false;

  static const _categories = ['Design', 'Engineering', 'Marketing', 'Data', 'Other'];

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final startup = Startup(
      id: '',
      name: _name.text.trim(),
      description: _desc.text.trim(),
      category: _category,
      website: _website.text.trim(),
      createdBy: widget.user.uid, // owner; status defaults to pending
    );
    await context.read<StartupRepository>().createStartup(startup);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register your startup')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your startup is reviewed before it can post.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 20),
                RoundedInput(
                  label: 'Startup name',
                  controller: _name,
                  icon: Icons.business_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                RoundedInput(
                  label: 'Description',
                  controller: _desc,
                  icon: Icons.description_outlined,
                  maxLines: 3,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 6),
                  child: Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                _Dropdown(
                  value: _category,
                  items: _categories,
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 16),
                RoundedInput(label: 'Website (optional)', controller: _website, icon: Icons.link),
                const SizedBox(height: 28),
                PillButton(label: 'Submit for review', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Reused rounded dropdown styled like the inputs.
class _Dropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _Dropdown({required this.value, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(16)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
