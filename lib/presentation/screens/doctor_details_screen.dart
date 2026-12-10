import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/appointment_details.dart';
import '../../domain/entities/doctor.dart';
import '../../domain/usecases/book_appointment.dart';
import '../../domain/usecases/get_appointment_details.dart';
import '../cubits/details/details_cubit.dart';
import '../cubits/details/details_state.dart';
import '../cubits/home/home_cubit.dart';
import '../l10n/app_strings.dart';
import '../widgets/favorite_button.dart';
import '../widgets/network_avatar.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/slot_chip.dart';
import '../widgets/state_views.dart';

/// Pagina de detalii: datele vin de la GET /feed/details.
class DoctorDetailsScreen extends StatelessWidget {
  const DoctorDetailsScreen({super.key, required this.doctorId});

  final String doctorId;

  static Future<void> open(BuildContext context, String doctorId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DoctorDetailsScreen(doctorId: doctorId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = context.select<HomeCubit, Doctor?>(
        (c) => c.state.doctorById(doctorId));

    if (doctor == null) {
      final l10n = context.l10n;
      return Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          title: l10n.doctorNotFound,
          message: l10n.doctorNotFoundMessage,
        ),
      );
    }

    return BlocProvider(
      // Cubit-ul primește use case-urile, nu repository-ul sau HTTP-ul.
      create: (context) => DetailsCubit(
        doctor: doctor,
        getDetails: context.read<GetAppointmentDetails>(),
        bookAppointment: context.read<BookAppointment>(),
      )..load(),
      child: _DetailsView(doctor: doctor),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({required this.doctor});

  final Doctor doctor;

  Future<void> _book(BuildContext context) async {
    final homeCubit = context.read<HomeCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10nRead;

    final appointment = await context.read<DetailsCubit>().book();
    if (appointment == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.bookingFailed)));
      return;
    }
    homeCubit.setAppointment(appointment);
    messenger.showSnackBar(SnackBar(
      content: Text(l10n.booked(doctor.name, l10n.date(appointment.date),
          l10n.time(appointment.time))),
    ));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();
    final l10n = context.l10n;

    return BlocBuilder<DetailsCubit, DetailsState>(
      builder: (context, state) {
        final details = state.details;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appointmentTitle(details?.title ?? 'Appointment')),
            actions: [
              FavoriteButton(
                isFavorite: doctor.isFavorite,
                onPressed: () => homeCubit.toggleFavorite(doctor.id),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: switch (state.status) {
            DetailsStatus.loading => LoadingView(message: l10n.loadingDetails),
            DetailsStatus.error => ErrorView(
                message: state.failure == null
                    ? l10n.somethingWentWrong
                    : l10n.failure(state.failure!),
                onRetry: context.read<DetailsCubit>().load,
              ),
            DetailsStatus.success =>
              _DetailsBody(doctor: doctor, details: details!, state: state),
          },
          bottomNavigationBar: details == null
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: state.canBook ? () => _book(context) : null,
                      child: state.bookingStatus == BookingStatus.submitting
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : Text(l10n.bookLabel(details.bookLabel),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({
    required this.doctor,
    required this.details,
    required this.state,
  });

  final Doctor doctor;
  final AppointmentDetails details;
  final DetailsState state;

  void _comingSoon(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10nRead.notAvailable(action))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<DetailsCubit>();
    final l10n = context.l10n;

    // Prețul medicului (dacă îl știm), altfel cel trimis de API.
    final price = doctor.price != null
        ? '\$${doctor.price!.toStringAsFixed(2)}'
        : details.payment.formatted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Center(
          child: Hero(
            tag: 'doctor-avatar-${doctor.id}',
            child: NetworkAvatar(
              url: doctor.avatarUrl,
              name: doctor.name,
              size: 120,
              radius: 28,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(child: Text(doctor.name, style: textTheme.titleLarge)),
        const SizedBox(height: 4),
        Center(
          child: Text('${l10n.specialty(doctor.specialty)} • ${details.clinic}',
              style: textTheme.bodySmall, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            if (doctor.rating != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: AppColors.star, size: 18),
                  const SizedBox(width: 2),
                  Text(doctor.rating!.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (doctor.reviewsCount != null)
                    Text(' · ${l10n.reviews(doctor.reviewsCount!)}',
                        style: textTheme.bodySmall),
                ],
              ),
            if (doctor.experienceYears != null)
              Text(l10n.years(doctor.experienceYears!), style: textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on_outlined,
                size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                  l10n.distance(
                      doctor.address, doctor.distanceMeters, doctor.distance),
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          children: [
            if (details.canMessage)
              RoundIconButton(
                icon: Icons.chat_bubble_outline,
                tooltip: l10n.message,
                filled: true,
                onPressed: () => _comingSoon(context, l10n.message),
              ),
            if (details.canCall)
              RoundIconButton(
                icon: Icons.call_outlined,
                tooltip: l10n.call,
                filled: true,
                onPressed: () => _comingSoon(context, l10n.call),
              ),
            if (details.canVideoCall)
              RoundIconButton(
                icon: Icons.videocam_outlined,
                tooltip: l10n.videoCall,
                filled: true,
                onPressed: () => _comingSoon(context, l10n.videoCall),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.payments_outlined, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(l10n.paymentLabel(details.payment.label),
                      style: textTheme.titleMedium)),
              Text(price,
                  style:
                      textTheme.titleMedium?.copyWith(color: AppColors.primary)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(l10n.detailsTitle(details.detailsTitle), style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(details.description,
            style: textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary, height: 1.5)),
        const SizedBox(height: 20),
        SlotSelector(
          title: l10n.workingHoursTitle(details.workingHoursTitle),
          slots: details.timeSlots.map((s) => s.label).toList(),
          selected: state.selectedTime,
          onSelected: cubit.selectTime,
          labelBuilder: l10n.time,
        ),
        const SizedBox(height: 20),
        SlotSelector(
          title: l10n.dateTitle(details.dateTitle),
          slots: details.dateSlots.map((s) => s.label).toList(),
          selected: state.selectedDate,
          onSelected: cubit.selectDate,
          labelBuilder: l10n.date,
        ),
      ],
    );
  }
}
