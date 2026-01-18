import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/user.dart';
part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  Future<void> loadHome() async {
    // 1- Load user data from AppService
    try {
      final User? user = GetIt.I<AppServices>().user;
      emit(
        state.copyWith(
          user: user,
          profileCompletion: 0.8,
          promoBanners: <String>[
            'assets/images/Shareek_Light.png',
            'assets/images/Shareek_Light1.png',
            'assets/images/Shareek_Dark.png',
          ],
          summaryItems: <HomeSummaryItem>[
            HomeSummaryItem(
              titleKey: LocaleKeys.appointments,
              value: '700',
              icon: Icons.calendar_today_outlined,
            ),
            HomeSummaryItem(
              titleKey: LocaleKeys.bookings,
              value: '200',
              icon: Icons.event_available_outlined,
            ),
            HomeSummaryItem(
              titleKey: LocaleKeys.clients,
              value: '1902',
              icon: Icons.people_outline,
            ),
            HomeSummaryItem(
              titleKey: LocaleKeys.total_revenue,
              value: '20',
              icon: Icons.payments_outlined,
            ),
          ],
          performanceSeries: const <List<double>>[
            <double>[5, 7, 9, 12, 10, 8],
            <double>[3, 6, 8, 11, 9, 7],
            <double>[6, 8, 7, 10, 12, 9],
          ],
          revenueSeries: const <List<double>>[
            <double>[2, 4, 6, 5, 7, 8],
            <double>[3, 5, 4, 6, 5, 7],
            <double>[4, 6, 5, 7, 6, 8],
          ],
          unreadMessagesCount: 2,
          upcomingAppointments: const <HomeAppointmentItem>[
            HomeAppointmentItem(
              name: 'محمد سعد',
              timeLabel: '10:00',
              dayKey: LocaleKeys.today,
              avatarAsset: 'assets/images/person_placeholder.png',
            ),
            HomeAppointmentItem(
              name: 'سالم',
              timeLabel: '12:30',
              dayKey: LocaleKeys.today,
              avatarAsset: 'assets/images/person_placeholder.png',
            ),
            HomeAppointmentItem(
              name: 'سعيد',
              timeLabel: '15:00',
              dayKey: LocaleKeys.tomorrow,
              avatarAsset: 'assets/images/person_placeholder.png',
            ),
          ],
        ),
      );
    } catch (e) {
      // ignore errors
    }
  }
}
