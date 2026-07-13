import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/startup.dart';
import '../../repositories/startup_repository.dart';

// Minimal admin review queue: pending startups with approve / reject. Access is
// gated by the `admins` collection (see ProfileScreen). Verifying here flips the
// startup's status live, which unlocks posting for that rep.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<StartupRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Verify startups')),
      body: StreamBuilder<List<Startup>>(
        stream: repo.pendingStartups(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final pending = snap.data!;
          if (pending.isEmpty) {
            return const Center(child: Text('Nothing pending review.', style: TextStyle(color: AppColors.muted)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pending.length,
            itemBuilder: (_, i) {
              final s = pending[i];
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
                    Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(s.description, style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PillButton(
                            label: 'Verify',
                            onPressed: () => repo.setStatus(s.id, VerificationStatus.verified),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => repo.setStatus(s.id, VerificationStatus.rejected),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEF4444),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            child: const Text('Reject'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
