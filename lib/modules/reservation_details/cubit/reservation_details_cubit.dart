import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/invoice_helper.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';

part 'reservation_details_state.dart';

class ReservationDetailsCubit extends Cubit<ReservationDetailsState> {
  final ReservationRepository _reservationRepository;
  final UserRepository _userRepository;
  final ServicesRepository _servicesRepository;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender =
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;
  final UserSettingsCubit _userSettingsCubit;

  ReservationDetailsCubit(
    this._reservationRepository,
    this._userRepository,
    this._servicesRepository,
    this._userSettingsCubit,
  ) : super(
          const ReservationDetailsState(),
        );

  Future<void> init({
    required String id,
    Reservation? reservation,
    User? specialist,
    User? createdBy,
  }) async {
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.loadData,
        properties: <String, dynamic>{
          'type': 'reservation_details',
          'reservation_id': reservation?.id ?? id,
        },
      ),
    );

    if (reservation != null) {
      _useProvidedDataImmediately(
        reservation: reservation,
        specialist: specialist,
        createdBy: createdBy,
      );
      _loadMissingUsersInBackground(
        reservation: reservation,
        existingSpecialist: specialist,
        existingCreatedBy: createdBy,
      );
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.reservationListLoadSuccess,
          properties: <String, dynamic>{'reservation_id': reservation.id},
        ),
      );
    } else {
      await _loadAllDataFromApi(id);
    }
  }

  void _useProvidedDataImmediately({
    required Reservation reservation,
    User? specialist,
    User? createdBy,
  }) {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.success,
        reservation: reservation,
        specialist: specialist,
        createdBy: createdBy,
        paymentMethod: reservation.paymentMethod,
        cashValue: reservation.totalPriceCash,
        creditValue: reservation.totalPriceCredit,
      ),
    );
  }

  void _loadMissingUsersInBackground({
    required Reservation reservation,
    User? existingSpecialist,
    User? existingCreatedBy,
  }) {
    final bool needsSpecialist = existingSpecialist == null &&
        reservation.specialistId != null &&
        reservation.specialistId!.isNotEmpty;

    final bool needsCreatedBy =
        existingCreatedBy == null && reservation.createdBy.isNotEmpty;

    if (!needsSpecialist && !needsCreatedBy) {
      return;
    }

    _loadMissingUsers(
      specialistId: needsSpecialist ? reservation.specialistId : null,
      createdById: needsCreatedBy ? reservation.createdBy : null,
    );
  }

  Future<void> _loadAllDataFromApi(String id) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      final UserPreferences userPreferences =
          GetIt.I<UserSettingsCubit>().state.userPreferences;

      final List<Future<dynamic>> futures = <Future>[
        _reservationRepository.getReservation(id).then(
              (Either<ApiException, Reservation> value) => value.fold(
                (ApiException l) => l,
                (Reservation reservation) => reservation,
              ),
            ),
        _servicesRepository
            .getAllServices(userPreferences: userPreferences)
            .then(
              (Either<ApiException, List<Service>> value) => value.fold(
                (ApiException l) => <Service>[],
                (List<Service> services) => services,
              ),
            ),
        _servicesRepository
            .getAllServicesPackages(userPreferences: userPreferences)
            .then(
              (Either<ApiException, List<ServicesPackage>> value) => value.fold(
                (ApiException l) => <ServicesPackage>[],
                (List<ServicesPackage> packages) => packages,
              ),
            ),
      ];

      final List<dynamic> results = await Future.wait(futures);
      if (results[0] is ApiException) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));
        _eventSender?.addEvent(
          AnalyticsEvent(
            _eventTags.reservationListLoadFailure,
            properties: <String, dynamic>{'reservation_id': id},
          ),
        );
        return;
      }

      final Reservation rawReservation = results[0] as Reservation;
      final List<Service> allServices = results[1] as List<Service>;
      final List<ServicesPackage> allServicesPackages =
          results[2] as List<ServicesPackage>;

      final Reservation populatedReservation = rawReservation.copyWith(
        services:
            allServices.getServicesByOrderItems(rawReservation.orderItems),
        servicesPackage: allServicesPackages
            .getServicesPackagesByOrderItems(rawReservation.orderItems),
      );

      await _loadUsersAndEmitFinalState(populatedReservation);
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.reservationListLoadSuccess,
          properties: <String, dynamic>{'reservation_id': rawReservation.id},
        ),
      );
    } catch (error) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.reservationListLoadFailure,
          properties: <String, dynamic>{'reservation_id': id},
        ),
      );
    }
  }

  Future<void> _loadMissingUsers({
    String? specialistId,
    String? createdById,
  }) async {
    try {
      final List<Future<User?>> userFutures = <Future<User?>>[];

      if (specialistId != null) {
        userFutures.add(_loadSingleUser(specialistId));
      }

      if (createdById != null) {
        userFutures.add(_loadSingleUser(createdById));
      }

      final List<User?> users = await Future.wait(userFutures);

      if (!isClosed) {
        User? newSpecialist = state.specialist;
        User? newCreatedBy = state.createdBy;

        int userIndex = 0;
        if (specialistId != null) {
          newSpecialist = users[userIndex++];
        }
        if (createdById != null) {
          newCreatedBy = users[userIndex];
        }

        emit(
          state.copyWith(
            specialist: newSpecialist,
            createdBy: newCreatedBy,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _loadUsersAndEmitFinalState(Reservation reservation) async {
    try {
      final List<Future<User?>> userFutures = <Future<User?>>[
        reservation.specialistId?.isNotEmpty == true
            ? _loadSingleUser(reservation.specialistId!)
            : Future.value(null),
        reservation.createdBy.isNotEmpty == true
            ? _loadSingleUser(reservation.createdBy)
            : Future.value(null),
      ];

      final List<User?> users = await Future.wait(userFutures);
      final User? specialist = users[0];
      final User? createdBy = users[1];

      emit(
        state.copyWith(
          requestStatus: RequestStatus.success,
          reservation: reservation,
          specialist: specialist,
          createdBy: createdBy,
          paymentMethod: reservation.paymentMethod,
          cashValue: reservation.totalPriceCash,
          creditValue: reservation.totalPriceCredit,
        ),
      );
    } catch (error) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  Future<User?> _loadSingleUser(String userId) async {
    final Either<ApiException, User> result =
        await _userRepository.getUserById(userId);
    return result.fold(
      (ApiException error) => null,
      (User user) => user,
    );
  }

  /// Updating current [Reservation] object.
  void setReservation(Reservation reservation) =>
      emit(state.copyWith(reservation: reservation));

  /// Change the selected payment method
  void changePaymentMethod(PaymentMethod paymentMethod) {
    emit(
      state.copyWith(
        paymentMethod: paymentMethod,
        cashValue: 0,
        creditValue: 0,
      ),
    );
  }

  /// Update cash value for cash or cash/credit payment
  void updateCashValue(double value) {
    emit(state.copyWith(cashValue: value));
  }

  /// Update credit value for credit or cash/credit payment
  void updateCreditValue(double value) {
    emit(state.copyWith(creditValue: value));
  }

  /// Update payment value for single payment methods (cash or credit)
  void updatePaymentValue(double value, PaymentMethod paymentMethod) {
    if (paymentMethod.isCash) {
      emit(state.copyWith(cashValue: value, creditValue: 0));
    } else if (paymentMethod.isCredit) {
      emit(state.copyWith(creditValue: value, cashValue: 0));
    }
  }

  Future<String?> generateInvoice({
    required BuildContext context,
    required AppServices appServices,
    required String currency,
    required Salon salon,
  }) async {
    // Early return if required data is not available
    if (state.reservation == null || state.specialist == null) {
      return LocaleKeys.error_occurred_while_generating_invoice.tr();
    }

    emit(state.copyWith(generateInvoiceStatus: RequestStatus.loading));
    try {
      final InvoiceData invoiceData = InvoiceData(
        salonName: appServices.salon?.name ?? '',
        creatorName: state.specialist!.name,
        reservation: state.reservation!,
        user: appServices.user!,
        currency: currency,
      );

      final InvoiceHelper invoiceHelper = await InvoiceHelper.init(
        invoiceData: invoiceData,
        salonImage: appServices.salon?.imagePath?.isNotBlank ?? false
            ? NetworkImage(
                appServices.salon!.imagePath!,
              )
            : null,
      );

      if (context.mounted) {
        return invoiceHelper
            .buildPdfReservationInvoice(
          context,
          invoiceData: invoiceData,
          language: kArLocale.languageCode,
          printDirectly: true,
        )
            // return invoiceHelper
            //     .createCustomInvoice(
            //   context: context,
            //   invoiceData: invoiceData,
            //   template: customTemplateMap,
            //   // printDirectly: true,
            // )
            .then(
          (value) {
            safeEmit(
              state.copyWith(
                generateInvoiceStatus: RequestStatus.success,
              ),
            );
            return null;
          },
        );
      }

      return null;
    } catch (error, stackTrace) {
      logger.e(
        'Error generating invoice: $error',
        stackTrace: stackTrace,
      );
      safeEmit(
        state.copyWith(
          generateInvoiceStatus: RequestStatus.failure,
        ),
      );
      return LocaleKeys.error_occurred_while_generating_invoice.tr();
    }
  }

  /// Update the reservation.
  /// Return the updated reservation if the request is successful.
  /// Return String if the request is failed.
  Future<Either<String, Reservation>> completeReservation({
    required bool payViaNearpay,
  }) async {
    // Early return if reservation is not available
    if (state.reservation == null) {
      return const Left('Reservation data not available');
    }
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.reservationUpdateAttempt,
        properties: <String, dynamic>{'reservation_id': state.reservation!.id},
      ),
    );

    final double actualPrice = state.reservation!.services.getTotalPrice +
        state.reservation!.servicesPackage.getTotalPrice;

    final double cash = state.cashValue;
    final double credit = state.creditValue;
    final double totalPaid = cash + credit;

    final Reservation reservation = state.reservation!.copyWith(
      // Wait for payment confirmation
      status: payViaNearpay ? null : ElementStatus.completed,
      paymentMethod: state.paymentMethod,
      totalPriceCash: state.cashValue,
      totalPriceCredit: state.creditValue,
      totalPrice: actualPrice,
      paidPrice: totalPaid,
      discount: totalPaid < actualPrice ? actualPrice - totalPaid : 0,
    );

    // Update the default payment method
    _userSettingsCubit.updateUserPreferences(
      _userSettingsCubit.state.userPreferences.copyWith(
        defaultPaymentMethod: reservation.paymentMethod,
      ),
    );

    return _reservationRepository
        .updateReservation(
          payViaNearpay: payViaNearpay,
          reservation: reservation,
        )
        .then(
          (Either<ApiException, Tuple2<Reservation, Client?>> value) =>
              value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              _eventSender?.addEvent(
                AnalyticsEvent(
                  _eventTags.reservationUpdateFailure,
                  properties: <String, dynamic>{
                    'reservation_id': state.reservation!.id,
                  },
                ),
              );
              return Left<String, Reservation>(l.message);
            },
            (Tuple2<Reservation, Client?> tuple) async {
              final Reservation r = tuple.value1;
              // Check if the reservation is completed & there is a notification close it.
              if (r.status.isCompleted || r.status.isCanceled) {
                await AppNotificationsServices.cancelNotification(
                  r.notificationId,
                );
              }

              final Reservation newReservation = reservation.copyWith(
                id: r.id,
                status: r.status,
              );

              isClosed
                  ? null
                  : emit(
                      state.copyWith(
                        requestStatus: RequestStatus.success,
                        reservation: newReservation,
                      ),
                    );

              logger.i(
                'Reservation completed successfully: \\${newReservation.toJson()}\\',
              );
              _eventSender?.addEvent(
                AnalyticsEvent(
                  _eventTags.reservationUpdateSuccess,
                  properties: <String, dynamic>{
                    'reservation_id': newReservation.id,
                  },
                ),
              );

              logger.i(
                'rrr Reservation completed successfully: ${r.toJson()}',
              );

              return Right<String, Reservation>(newReservation);
            },
          ),
        );
  }

  /// Cancel the reservation.
  ///
  Future<Either<String, Reservation>> cancelReservation() async {
    // Early return if reservation is not available
    if (state.reservation == null) {
      return const Left('Reservation data not available');
    }
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final Reservation reservation = state.reservation!;
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.reservationUpdateAttempt,
        properties: <String, dynamic>{'reservation_id': reservation.id},
      ),
    );
    return _reservationRepository.cancelReservation(reservation.id??'').then(
          (Either<ApiException, void> value) => value.fold((ApiException l) {
            safeEmit(state.copyWith(requestStatus: RequestStatus.failure));
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.reservationUpdateFailure,
                properties: <String, dynamic>{'reservation_id': reservation.id},
              ),
            );
            return Left<String, Reservation>(l.message);
          }, (r) async {
            final Reservation updatedReservation = reservation.copyWith(
              status: ElementStatus.canceled,
            );
            safeEmit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                reservation: updatedReservation,
              ),
            );
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.reservationUpdateSuccess,
                properties: <String, dynamic>{
                  'reservation_id': updatedReservation.id,
                },
              ),
            );
            return Right<String, Reservation>(updatedReservation);
          }),
        );
  }

  /// Updates the request status
  void updateRequestStatus(RequestStatus status) => emit(state.copyWith(requestStatus: status));
}
