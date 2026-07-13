import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/application.dart';
import '../../models/opportunity.dart';
import '../../repositories/application_repository.dart';
import 'my_applications_screen.dart' show statusColor;

// Startup-side control room. Changing a status here writes to Firestore, which
// the student's My Applications screen picks up live. This is the two-sided
// real-time moment for the demo.
class ApplicantsScreen extends StatelessWidget {
  final Opportunity opportunity;
  const ApplicantsScreen({super.key, required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ApplicationRepository>();
    return Scaffold(
      appBar: AppBar(title: Text('Applicants · ${opportunity.title}')),
      body: StreamBuilder<List<Application>>(
        stream: repo.forOpportunity(opportunity.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final apps = [...snap.data!]
            ..sort((a, b) => (b.appliedAt ?? DateTime(2000)).compareTo(a.appliedAt ?? DateTime(2000)));
          if (apps.isEmpty) {
            return const Center(child: Text('No applicants yet.', style: TextStyle(color: AppColors.muted)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: apps.length,
            itemBuilder: (_, i) {
              final a = apps[i];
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
                        InitialsAvatar(name: a.studentName, imageUrl: a.studentPhotoUrl, size: 40),
                        const SizedBox(width: 12),
                        Expanded(child: Text(a.studentName, style: const TextStyle(fontWeight: FontWeight.w700))),
                        StatusPill(a.status.label, statusColor(a.status)),
                      ],
                    ),
                    if (a.note.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(a.note, style: const TextStyle(color: AppColors.muted)),
                    ],
                    const SizedBox(height: 10),
                    // Status control: writes the new status straight to Firestore.
                    Align(
                      alignment: Alignment.centerRight,
                      child: DropdownButton<ApplicationStatus>(
                        value: a.status,
                        items: ApplicationStatus.values
                            .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                            .toList(),
                        onChanged: (s) {
                          if (s != null) repo.setStatus(a.id, s);
                        },
                      ),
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
