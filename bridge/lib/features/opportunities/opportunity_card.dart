import 'package:flutter/material.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/opportunity.dart';

// White card, soft shadow, ~20px corners: logo + title + subtitle + chips + meta.
class OpportunityCard extends StatelessWidget {
  final Opportunity o;
  final VoidCallback onTap;
  const OpportunityCard({super.key, required this.o, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialsAvatar(name: o.startupName, imageUrl: o.startupLogoUrl, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(o.startupName, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (o.category.isNotEmpty) TagChip(o.category),
                TagChip(o.locationType.label),
                if (o.skillsRequired.isNotEmpty) TagChip(o.skillsRequired.first),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: AppColors.muted),
                const SizedBox(width: 4),
                Text('${o.commitmentHrsPerWeek} hrs/week',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(width: 16),
                const Icon(Icons.volunteer_activism_outlined, size: 16, color: AppColors.muted),
                const SizedBox(width: 4),
                Text(o.compensationType.label,
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
