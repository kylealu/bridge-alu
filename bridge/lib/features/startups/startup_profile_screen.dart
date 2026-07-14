import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/startup.dart';
import '../../repositories/startup_repository.dart';

// A read-only startup profile. Students reach it by tapping a startup on an
// opportunity; it streams the startup doc so the verification badge stays live.
class StartupProfileScreen extends StatelessWidget {
  final String startupId;
  const StartupProfileScreen({super.key, required this.startupId});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<StartupRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Startup')),
      body: StreamBuilder<Startup?>(
        stream: repo.watchById(startupId),
        builder: (context, snap) {
          if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data;
          if (s == null) {
            return const Center(
              child: Text('Startup not found.', style: TextStyle(color: AppColors.muted)),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  InitialsAvatar(name: s.name, imageUrl: s.logoUrl, size: 60),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        StartupVerificationBadge(status: s.status),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (s.category.isNotEmpty) ...[
                const Text('Category', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: TagChip(s.category)),
                const SizedBox(height: 20),
              ],
              const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 6),
              Text(s.description.isEmpty ? 'No description yet.' : s.description,
                  style: const TextStyle(height: 1.5)),
              if (s.website.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('Website', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 6),
                Text(s.website, style: const TextStyle(color: AppColors.heroA)),
              ],
            ],
          );
        },
      ),
    );
  }
}

// Verified / pending / rejected badge, reused on the startup's own profile too.
class StartupVerificationBadge extends StatelessWidget {
  final VerificationStatus status;
  const StartupVerificationBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      VerificationStatus.verified => const Color(0xFF10B981),
      VerificationStatus.pending => const Color(0xFFF59E0B),
      VerificationStatus.rejected => const Color(0xFFEF4444),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == VerificationStatus.verified) ...[
          const Icon(Icons.verified, size: 16, color: Color(0xFF10B981)),
          const SizedBox(width: 4),
        ],
        StatusPill(status.label, color),
      ],
    );
  }
}
