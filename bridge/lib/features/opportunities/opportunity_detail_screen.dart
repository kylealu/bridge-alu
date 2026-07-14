import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/app_user.dart';
import '../../models/application.dart';
import '../../models/opportunity.dart';
import '../../repositories/application_repository.dart';
import '../startups/startup_profile_screen.dart';

class OpportunityDetailScreen extends StatefulWidget {
  final Opportunity opportunity;
  final AppUser user;
  const OpportunityDetailScreen({super.key, required this.opportunity, required this.user});
  @override
  State<OpportunityDetailScreen> createState() => _OpportunityDetailScreenState();
}

class _OpportunityDetailScreenState extends State<OpportunityDetailScreen> {
  bool _checking = true;
  bool _applied = false;
  bool _submitting = false;

  ApplicationRepository get _repo => context.read<ApplicationRepository>();

  @override
  void initState() {
    super.initState();
    _repo.hasApplied(widget.opportunity.id, widget.user.uid).then((v) {
      if (mounted) setState(() { _applied = v; _checking = false; });
    });
  }

  Future<void> _apply() async {
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ApplySheet(opportunity: widget.opportunity),
    );
    if (note == null) return; // cancelled
    setState(() => _submitting = true);
    final app = Application(
      id: '',
      opportunityId: widget.opportunity.id,
      opportunityTitle: widget.opportunity.title,
      startupName: widget.opportunity.startupName,
      studentUid: widget.user.uid,
      studentName: widget.user.name,
      studentPhotoUrl: widget.user.photoUrl,
      note: note,
    );
    await _repo.apply(app);
    if (!mounted) return;
    setState(() { _submitting = false; _applied = true; });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Application sent. Track it in Applications.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.opportunity;
    final isStudent = widget.user.role == UserRole.student;
    return Scaffold(
      appBar: AppBar(title: const Text('Opportunity')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => StartupProfileScreen(startupId: o.startupId)),
              ),
              child: Row(
                children: [
                  InitialsAvatar(name: o.startupName, imageUrl: o.startupLogoUrl, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        Row(
                          children: [
                            Text(o.startupName, style: const TextStyle(color: AppColors.muted)),
                            const SizedBox(width: 4),
                            const Text('· View profile',
                                style: TextStyle(color: AppColors.heroA, fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _MetaRow(icon: Icons.schedule, text: '${o.commitmentHrsPerWeek} hrs/week'),
            _MetaRow(icon: Icons.place_outlined, text: o.locationType.label),
            _MetaRow(icon: Icons.volunteer_activism_outlined, text: o.compensationType.label),
            const SizedBox(height: 20),
            const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            Text(o.description, style: const TextStyle(height: 1.5, color: AppColors.ink)),
            if (o.skillsRequired.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Skills', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: o.skillsRequired.map((s) => TagChip(s)).toList()),
            ],
            const SizedBox(height: 30),
            if (isStudent)
              _checking
                  ? const Center(child: CircularProgressIndicator())
                  : _applied
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.field,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text('Already applied',
                              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.muted)),
                        )
                      : PillButton(label: 'Apply now', loading: _submitting, onPressed: _apply),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaRow({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.muted),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 15)),
        ]),
      );
}

// Bottom sheet that collects an optional note, then returns it to _apply.
class _ApplySheet extends StatefulWidget {
  final Opportunity opportunity;
  const _ApplySheet({required this.opportunity});
  @override
  State<_ApplySheet> createState() => _ApplySheetState();
}

class _ApplySheetState extends State<_ApplySheet> {
  final _note = TextEditingController();
  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Apply to ${widget.opportunity.title}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Add a short note for the team (optional).',
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          RoundedInput(
            label: 'Note',
            controller: _note,
            icon: Icons.edit_note,
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          PillButton(label: 'Submit application', onPressed: () => Navigator.pop(context, _note.text.trim())),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
