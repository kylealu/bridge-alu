import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme.dart';
import '../../models/app_user.dart';
import '../../repositories/opportunity_repository.dart';
import 'discovery_cubit.dart';
import 'opportunity_card.dart';
import 'opportunity_detail_screen.dart';

class DiscoveryScreen extends StatelessWidget {
  final AppUser user;
  const DiscoveryScreen({super.key, required this.user});

  static const _categories = ['All', 'Design', 'Engineering', 'Marketing', 'Data', 'Other'];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => DiscoveryCubit(ctx.read<OpportunityRepository>()),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<DiscoveryCubit, DiscoveryState>(
            builder: (context, state) {
              final cubit = context.read<DiscoveryCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello, ${user.name.split(' ').first}',
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                        const Text('Find real experience to build on.',
                            style: TextStyle(color: AppColors.muted)),
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: cubit.setQuery,
                          decoration: InputDecoration(
                            hintText: 'Search opportunities...',
                            prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                            filled: true,
                            fillColor: AppColors.field,
                            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _categories.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final c = _categories[i];
                              final selected = state.category == c;
                              return GestureDetector(
                                onTap: () => cubit.setCategory(c),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected ? AppColors.ink : AppColors.field,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(c,
                                      style: TextStyle(
                                          color: selected ? Colors.white : AppColors.ink,
                                          fontWeight: FontWeight.w600)),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  Expanded(
                    child: state.loading
                        ? const Center(child: CircularProgressIndicator())
                        : state.visible.isEmpty
                            ? const _EmptyState()
                            : ListView(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                children: state.visible
                                    .map((o) => OpportunityCard(
                                          o: o,
                                          onTap: () => Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  OpportunityDetailScreen(opportunity: o, user: user),
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No open opportunities match yet.\nCheck back soon.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
        ),
      );
}
