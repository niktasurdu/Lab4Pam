import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/home/home_cubit.dart';
import '../cubits/home/home_state.dart';
import '../l10n/app_strings.dart';
import '../widgets/appointment_card.dart';
import '../widgets/doctor_card.dart';
import '../widgets/language_button.dart';
import '../widgets/network_avatar.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import '../widgets/service_tile.dart';
import '../widgets/sort_menu_button.dart';
import '../widgets/state_views.dart';
import 'doctor_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<HomeCubit, HomeState>(
      // Eroare la pull-to-refresh: datele rămân, arătăm doar un mesaj.
      listenWhen: (prev, curr) =>
          curr.refreshFailure != null &&
          prev.refreshFailure != curr.refreshFailure,
      listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10nRead.failure(state.refreshFailure!)))),
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        return switch (state.status) {
          HomeStatus.loading => LoadingView(message: l10n.loadingFromServer),
          HomeStatus.error => ErrorView(
              message: state.failure == null
                  ? l10n.somethingWentWrong
                  : l10n.failure(state.failure!),
              onRetry: cubit.load,
            ),
          HomeStatus.empty => EmptyView(
              icon: Icons.medical_information_outlined,
              title: l10n.noDoctorsYet,
              message: l10n.serverReturnedNoDoctors,
              actionLabel: l10n.reload,
              onAction: cubit.load,
            ),
          HomeStatus.success => _HomeContent(state: state),
        };
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final doctors = state.visibleDoctors;
    final user = state.user;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    if (user != null)
                      NetworkAvatar(url: user.avatarUrl, name: user.name, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user == null
                                ? ''
                                : l10n.greeting(user.greeting, user.name),
                            style: textTheme.titleLarge,
                          ),
                          Text(user == null ? '' : l10n.subtitle(user.subtitle),
                              style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const LanguageButton(),
                    const SizedBox(width: 8),
                    RoundIconButton(
                      icon: Icons.notifications_none,
                      tooltip: l10n.notifications,
                      showBadge: state.hasUnreadNotifications,
                      onPressed: () {
                        cubit.markNotificationsRead();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(context.l10nRead.noNewNotifications)));
                      },
                    ),
                  ],
                ),
                if (state.isRefreshing) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 20),
                SearchField(
                  hint: l10n.searchHint(state.searchHint),
                  initialValue: state.query,
                  onChanged: cubit.search,
                ),
                if (state.appointment != null) ...[
                  const SizedBox(height: 20),
                  AppointmentCard(appointment: state.appointment!),
                ],
                const SizedBox(height: 20),
                SectionHeader(
                  title: l10n.healthServices,
                  actionLabel: state.selectedService != null ? l10n.showAll : null,
                  onAction: () => cubit.selectService(state.selectedService!),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.services.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final service = state.services[i];
                      return ServiceTile(
                        service: service,
                        selected: service.id == state.selectedService,
                        onTap: () => cubit.selectService(service.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SectionHeader(
                  title: l10n.nearbyDoctors(doctors.length),
                  trailing: SortMenuButton(
                    current: state.sort,
                    onSelected: cubit.changeSort,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (doctors.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                title: l10n.noDoctorsFound,
                message: l10n.tryAnotherSearch,
                actionLabel: l10n.clearFilters,
                onAction: cubit.clearFilters,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: doctors.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final doctor = doctors[i];
                  return DoctorCard(
                    doctor: doctor,
                    onTap: () => DoctorDetailsScreen.open(context, doctor.id),
                    onToggleFavorite: () => cubit.toggleFavorite(doctor.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
