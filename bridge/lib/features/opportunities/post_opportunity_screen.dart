import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/opportunity.dart';
import '../../models/startup.dart';
import '../../repositories/opportunity_repository.dart';

class PostOpportunityScreen extends StatefulWidget {
  final Startup startup; // verified startup posting the role
  final Opportunity? existing; // when set, this screen edits instead of creates
  const PostOpportunityScreen({super.key, required this.startup, this.existing});
  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _skills = TextEditingController();
  final _hours = TextEditingController(text: '5');
  String _category = 'Design';
  LocationType _location = LocationType.onCampus;
  CompensationType _comp = CompensationType.unpaid;
  bool _saving = false;

  static const _categories = ['Design', 'Engineering', 'Marketing', 'Data', 'Other'];

  @override
  void initState() {
    super.initState();
    // Edit mode: prefill every field from the existing opportunity.
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title;
      _desc.text = e.description;
      _skills.text = e.skillsRequired.join(', ');
      _hours.text = e.commitmentHrsPerWeek.toString();
      _category = _categories.contains(e.category) ? e.category : _category;
      _location = e.locationType;
      _comp = e.compensationType;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _skills.dispose();
    _hours.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final skills = _skills.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final hours = int.tryParse(_hours.text.trim()) ?? 0;
    final repo = context.read<OpportunityRepository>();

    if (widget.existing != null) {
      // Update: change only the editable content fields.
      await repo.update(widget.existing!.id, {
        'title': _title.text.trim(),
        'description': _desc.text.trim(),
        'category': _category,
        'skillsRequired': skills,
        'commitmentHrsPerWeek': hours,
        'locationType': _location.value,
        'compensationType': _comp.value,
      });
    } else {
      final o = Opportunity(
        id: '',
        startupId: widget.startup.id,
        startupName: widget.startup.name,       // denormalized
        startupLogoUrl: widget.startup.logoUrl, // denormalized
        title: _title.text.trim(),
        description: _desc.text.trim(),
        category: _category,
        skillsRequired: skills,
        commitmentHrsPerWeek: hours,
        locationType: _location,
        compensationType: _comp,
      );
      await repo.create(o);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Post an opportunity' : 'Edit opportunity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoundedInput(
                  label: 'Title',
                  controller: _title,
                  icon: Icons.title,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                RoundedInput(
                  label: 'Description',
                  controller: _desc,
                  icon: Icons.description_outlined,
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                RoundedInput(
                  label: 'Skills (comma separated)',
                  controller: _skills,
                  icon: Icons.psychology_outlined,
                ),
                const SizedBox(height: 16),
                RoundedInput(
                  label: 'Commitment (hrs/week)',
                  controller: _hours,
                  icon: Icons.schedule,
                  keyboardType: TextInputType.number,
                  validator: (v) => (int.tryParse(v ?? '') == null) ? 'Enter a number' : null,
                ),
                const SizedBox(height: 16),
                _LabeledDropdown<String>(
                  label: 'Category',
                  value: _category,
                  items: _categories,
                  itemLabel: (e) => e,
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 16),
                _LabeledDropdown<LocationType>(
                  label: 'Location',
                  value: _location,
                  items: LocationType.values,
                  itemLabel: (e) => e.label,
                  onChanged: (v) => setState(() => _location = v!),
                ),
                const SizedBox(height: 16),
                _LabeledDropdown<CompensationType>(
                  label: 'Compensation',
                  value: _comp,
                  items: CompensationType.values,
                  itemLabel: (e) => e.label,
                  onChanged: (v) => setState(() => _comp = v!),
                ),
                const SizedBox(height: 28),
                PillButton(
                    label: widget.existing == null ? 'Publish' : 'Save changes',
                    loading: _saving,
                    onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(16)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              items: items
                  .map((e) => DropdownMenuItem<T>(value: e, child: Text(itemLabel(e))))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
