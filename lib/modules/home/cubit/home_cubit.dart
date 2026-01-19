import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/constants/app_strings.dart';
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
            const HomeSummaryItem(
              titleKey: LocaleKeys.appointments,
              value: '700',
              icon: AppStrings.calendarIcon,
            ),
            const HomeSummaryItem(
              titleKey: LocaleKeys.bookings,
              value: '200',
              icon: AppStrings.packageReceiveIcon,
            ),
            const HomeSummaryItem(
              titleKey: LocaleKeys.clients,
              value: '1902',
              icon: AppStrings.peopleIcon,
            ),
            const HomeSummaryItem(
              titleKey: LocaleKeys.total_revenue,
              value: '20',
              icon: AppStrings.sarIcon,
            ),
          ],
          performanceSeries: const <List<double>>[
            <double>[5, 7, 9, 12, 10, 8],
            <double>[3, 6, 8, 11, 9, 7],
            <double>[6, 8, 7, 10, 12, 9],
          ],
          revenueUsers: <RevenueUserData>[
            RevenueUserData(
              name: 'Aisha',
              series: <RevenuePoint>[
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 1, 1),
                  value: 2000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 2, 1),
                  value: 4000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 3, 1),
                  value: 6000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 4, 1),
                  value: 5000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 5, 1),
                  value: 7000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 6, 1),
                  value: 8000,
                ),
              ],
              avatarUrl: '',
            ),
            RevenueUserData(
              name: 'Rami',
              series: <RevenuePoint>[
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 1, 1),
                  value: 3000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 2, 1),
                  value: 5000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 3, 1),
                  value: 4000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 4, 1),
                  value: 6000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 5, 1),
                  value: 5000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 6, 1),
                  value: 7000,
                ),
              ],
              avatarUrl: '',
            ),
            RevenueUserData(
              name: 'Lina',
              series: <RevenuePoint>[
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 1, 1),
                  value: 4000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 2, 1),
                  value: 6000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 3, 1),
                  value: 5000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 4, 1),
                  value: 7000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 5, 1),
                  value: 6000,
                ),
                RevenuePoint(
                  time: DateTime(DateTime.now().year, 6, 1),
                  value: 8000,
                ),
              ],
              avatarUrl: '',
            ),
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
