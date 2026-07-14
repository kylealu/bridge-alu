import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/demo_seed.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/app_user.dart';
import '../../models/opportunity.dart';
import '../../models/startup.dart';
import '../../repositories/opportunity_repository.dart';
import '../../repositories/startup_repository.dart';
import '../applications/applicants_screen.dart';
import '../startups/create_startup_screen.dart';
import 'post_opportunity_screen.dart';

class MyPostingsScreen extends StatelessWidget {
  final AppUser user;
  const MyPostingsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final startupRepo = context.read<StartupRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('My postings')),
      // First stream: does this rep have a startup, and is it verified?
      body: StreamBuilder<Startup?>(
        stream: startupRepo.myStartup(user.uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final startup = snap.data;
          if (startup == null) return _RegisterPrompt(user: user);

          final verified = startup.status == VerificationStatus.verified;
          return Column(
            children: [
              _VerificationBanner(startup: startup),
              if (!verified)
                const Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('You can post once your startup is verified.',
                          textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                    ),
                  ),
                )
              else
                Expanded(child: _PostingsList(startup: startup)),
            ],
          );
        },
      ),
      floatingActionButton: StreamBuilder<Startup?>(
        stream: startupRepo.myStartup(user.uid),
        builder: (context, snap) {
          final startup = snap.data;
          if (startup == null || startup.status != VerificationStatus.verified) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton.extended(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.ink,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PostOpportunityScreen(startup: startup)),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Post', style: TextStyle(fontWeight: FontWeight.w700)),
          );
        },
      ),
    );
  }
}

class _RegisterPrompt extends StatelessWidget {
  final AppUser user;
  const _RegisterPrompt({required this.user});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.rocket_launch_outlined, size: 56, color: AppColors.muted),
              const SizedBox(height: 16),
              const Text('Register your startup to start posting.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 24),
              PillButton(
                label: 'Register startup',
                expand: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => CreateStartupScreen(user: user)),
                ),
              ),
            ],
          ),
        ),
      );
}

class _VerificationBanner extends StatelessWidget {
  final Startup startup;
  const _VerificationBanner({required this.startup});
  @override
  Widget build(BuildContext context) {
    final color = switch (startup.status) {
      VerificationStatus.verified => const Color(0xFF10B981),
      VerificationStatus.pending => const Color(0xFFF59E0B),
      VerificationStatus.rejected => const Color(0xFFEF4444),
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          InitialsAvatar(name: startup.name, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(startup.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(startup.status.label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PostingsList extends StatelessWidget {
  final Startup startup;
  const _PostingsList({required this.startup});

  // Confirm, then hard-delete the opportunity. Repo is captured before the await
  // so we never touch a stale context afterwards.
  Future<void> _confirmDelete(BuildContext context, String id) async {
    final repo = context.read<OpportunityRepository>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete posting?'),
        content: const Text('This permanently removes the opportunity.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (ok == true) await repo.delete(id);
  }

  @override
  Widget build(BuildContext context) {
    final oppRepo = context.read<OpportunityRepository>();
    return StreamBuilder<List<Opportunity>>(
      stream: oppRepo.byStartup(startup.id),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final list = [...snap.data!]
          ..sort((a, b) => (b.postedAt ?? DateTime(2000)).compareTo(a.postedAt ?? DateTime(2000)));
        return Column(
          children: [
            // Debug-only helper to populate the demo. Never appears in a release build.
            if (kDebugMode)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4),
                  child: TextButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await seedDemoOpportunities(oppRepo, startup);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Added 6 sample opportunities.')),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Seed samples'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                  ),
                ),
              ),
            if (list.isEmpty)
              const Expanded(
                child: Center(
                  child: Text('No postings yet. Tap Post to add one.',
                      style: TextStyle(color: AppColors.muted)),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
            final o = list[i];
            final open = o.status == OpportunityStatus.open;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(o.title, style: const TextStyle(fontWeight: FontWeight.w700))),
                      StatusPill(open ? 'Open' : 'Closed',
                          open ? const Color(0xFF10B981) : AppColors.muted),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ApplicantsScreen(opportunity: o)),
                        ),
                        icon: const Icon(Icons.people_outline, size: 18),
                        label: const Text('Applicants'),
                        style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                      ),
                      const Spacer(),
                      if (open)
                        TextButton(
                          onPressed: () => context.read<OpportunityRepository>().close(o.id),
                          child: const Text('Close', style: TextStyle(color: AppColors.muted)),
                        ),
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PostOpportunityScreen(startup: startup, existing: o),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => _confirmDelete(context, o.id),
                        icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                      ),
                    ],
                  ),
                ],
              ),
            );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
