import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/app_user.dart';
import '../../models/application.dart';
import '../../repositories/application_repository.dart';

// Maps an application status to a color for the pill.
Color statusColor(ApplicationStatus s) => switch (s) {
      ApplicationStatus.applied => AppColors.muted,
      ApplicationStatus.underReview => const Color(0xFFF59E0B),
      ApplicationStatus.accepted => const Color(0xFF10B981),
      ApplicationStatus.rejected => const Color(0xFFEF4444),
    };

class MyApplicationsScreen extends StatelessWidget {
  final AppUser user;
  const MyApplicationsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ApplicationRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('My applications')),
      // StreamBuilder binds the live Firestore stream straight into the list, so
      // a status change made by a startup shows here instantly.
      body: StreamBuilder<List<Application>>(
        stream: repo.myApplications(user.uid),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final apps = [...snap.data!]
            ..sort((a, b) => (b.appliedAt ?? DateTime(2000)).compareTo(a.appliedAt ?? DateTime(2000)));
          if (apps.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('You have not applied to anything yet.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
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
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.opportunityTitle,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(a.startupName, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                        ],
                      ),
                    ),
                    StatusPill(a.status.label, statusColor(a.status)),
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
