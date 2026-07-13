import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/app_user.dart';
import '../../models/application.dart';
import '../../repositories/application_repository.dart';
import '../../repositories/startup_repository.dart';
import '../auth/auth_cubit.dart';
import '../startups/admin_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AppUser user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isStudent = user.role == UserRole.student;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Gradient hero banner behind a circular avatar (reference detail).
            Container(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
              decoration: const BoxDecoration(gradient: AppColors.gradient),
              child: Column(
                children: [
                  InitialsAvatar(name: user.name, imageUrl: user.photoUrl, size: 84),
                  const SizedBox(height: 12),
                  Text(user.name,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(user.role.label, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (isStudent) _StudentBody(user: user) else _StartupBody(user: user),

            // Admin entry, only visible if this uid is in the `admins` collection.
            StreamBuilder<bool>(
              stream: context.read<StartupRepository>().isAdmin(user.uid),
              builder: (context, snap) {
                if (snap.data != true) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.verified_user_outlined),
                    title: const Text('Verify startups (admin)'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const AdminScreen())),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: OutlinedButton.icon(
                onPressed: () => context.read<AuthCubit>().signOut(),
                icon: const Icon(Icons.logout, color: Color(0xFFEF4444)),
                label: const Text('Log out', style: TextStyle(color: Color(0xFFEF4444))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.line),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentBody extends StatelessWidget {
  final AppUser user;
  const _StudentBody({required this.user});
  @override
  Widget build(BuildContext context) {
    final repo = context.read<ApplicationRepository>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Live stats from the applications stream.
          StreamBuilder<List<Application>>(
            stream: repo.myApplications(user.uid),
            builder: (context, snap) {
              final apps = snap.data ?? const [];
              final accepted = apps.where((a) => a.status == ApplicationStatus.accepted).length;
              return Row(
                children: [
                  _Stat(label: 'Applications', value: apps.length.toString()),
                  _Stat(label: 'Accepted', value: accepted.toString()),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              TextButton.icon(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => EditProfileScreen(user: user))),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(foregroundColor: AppColors.ink),
              ),
            ],
          ),
          Text(user.bio.isEmpty ? 'No bio yet.' : user.bio,
              style: const TextStyle(color: AppColors.muted, height: 1.4)),
          const SizedBox(height: 20),
          const Text('Skills', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 10),
          if (user.skills.isEmpty)
            const Text('No skills added yet.', style: TextStyle(color: AppColors.muted))
          else
            Wrap(spacing: 8, runSpacing: 8, children: user.skills.map((s) => TagChip(s)).toList()),
        ],
      ),
    );
  }
}

class _StartupBody extends StatelessWidget {
  final AppUser user;
  const _StartupBody({required this.user});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Account', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Text(user.email, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 8),
            const Text('Manage your startup and postings from the Postings tab.',
                style: TextStyle(color: AppColors.muted)),
          ],
        ),
      );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      );
}
