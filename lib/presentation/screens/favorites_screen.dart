import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/home/home_cubit.dart';
import '../cubits/home/home_state.dart';
import '../l10n/app_strings.dart';
import '../widgets/doctor_card.dart';
import '../widgets/state_views.dart';
import 'doctor_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        if (state.status == HomeStatus.loading) return const LoadingView();
        if (state.status == HomeStatus.error) {
          return ErrorView(
            message: state.failure == null
                ? l10n.somethingWentWrong
                : l10n.failure(state.failure!),
            onRetry: cubit.load,
          );
        }

        final favorites = state.favorites;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(l10n.favoriteDoctors,
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(
              child: favorites.isEmpty
                  ? EmptyView(
                      icon: Icons.favorite_border,
                      title: l10n.noFavoritesYet,
                      message: l10n.noFavoritesMessage,
                      actionLabel: onBrowse == null ? null : l10n.browseDoctors,
                      onAction: onBrowse,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: favorites.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final doctor = favorites[i];
                        return DoctorCard(
                          key: ValueKey(doctor.id),
                          doctor: doctor,
                          onTap: () =>
                              DoctorDetailsScreen.open(context, doctor.id),
                          onToggleFavorite: () =>
                              cubit.toggleFavorite(doctor.id),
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
