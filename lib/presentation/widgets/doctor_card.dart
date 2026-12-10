import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/doctor.dart';
import '../l10n/app_strings.dart';
import 'favorite_button.dart';
import 'network_avatar.dart';

/// Element din lista de medici (folosit în Home și în Favorites).
class DoctorCard extends StatelessWidget {
  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Doctor doctor;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final strong = textTheme.bodySmall
        ?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Hero(
                tag: 'doctor-avatar-${doctor.id}',
                child: NetworkAvatar(
                  url: doctor.avatarUrl,
                  name: doctor.name,
                  size: 64,
                  radius: 14,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor.name, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(l10n.specialty(doctor.specialty),
                        style: textTheme.bodySmall
                            ?.copyWith(color: AppColors.primary)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            l10n.distance(doctor.address,
                                doctor.distanceMeters, doctor.distance),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    if (doctor.rating != null ||
                        doctor.experienceYears != null ||
                        doctor.price != null) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (doctor.rating != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 16, color: AppColors.star),
                                const SizedBox(width: 2),
                                Text(doctor.rating!.toStringAsFixed(1),
                                    style: strong),
                                if (doctor.reviewsCount != null)
                                  Text(' (${doctor.reviewsCount})',
                                      style: textTheme.bodySmall),
                              ],
                            ),
                          if (doctor.experienceYears != null)
                            Text(l10n.years(doctor.experienceYears!),
                                style: textTheme.bodySmall),
                          if (doctor.price != null)
                            Text('\$${doctor.price!.toStringAsFixed(0)}',
                                style: strong),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              FavoriteButton(
                isFavorite: doctor.isFavorite,
                onPressed: onToggleFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
