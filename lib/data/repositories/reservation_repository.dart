import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/global.dart';

class ReservationRepository extends AbstractRepository {
  final String ordersEndpoint = Endpoints.orders;
  final String ordersAttach = '${Endpoints.orders}/attach';
  final String ordersDetach = '${Endpoints.orders}/detach';
  final String ordersAccept = '${Endpoints.orders}/accept';
  final String ordersCancel = '${Endpoints.orders}/cancel';
  final String ordersConfirm = '${Endpoints.orders}/confirm';

  ReservationRepository({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  /// Returns a list of reservations for the current user either is a specialist or a user.
  /// - [reservationFilter] is an optional parameter to filter the reservations.
  ///
  Future<Either<ApiException, List<Reservation>>> getReservation({
    FilterData? reservationFilter,
  }) async {
    try {
      final List<Reservation> reservations = <Reservation>[];
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            ordersEndpoint,
            // queryParameters: <String, dynamic>{
            //   'salon_id': salonId,
            // },
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          reservations.add(Reservation.fromResponse(item));
        }
      }
      return Right<ApiException, List<Reservation>>(reservations);
    } on ApiException catch (error) {
      return Left<ApiException, List<Reservation>>(error);
    } catch (error) {
      logger.e('Get reservation error: $error');
      return Left<ApiException, List<Reservation>>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Book new reservation.
  /// - [reservation] is the reservation to be booked.
  ///
  /// Returns the id of the reservation.

  Future<Either<ApiException, Reservation>> createReservation({
    required Reservation reservation,
    Client? client,
  }) async {
    Client? newClient;
    Reservation? newReservation;

    try {
      // First check if the client exists. if there is no client with the same phone number, create a new client.
      if (client != null) {
        await createClient(client).then(
          (Either<ApiException, Client> value) => value.fold(
            (ApiException l) => null,
            (Client r) => newClient = r,
          ),
        );
      }

      final dynamic response = await apiBaseHelper
          .post(
        endpoint: ordersEndpoint,
        body: FormData.fromMap(
          reservation.status.isCompleted
              ? <String, dynamic>{
                  'created_by_id': reservation.createdBy,
                  'user_id': reservation.specialistId,
                  'customer_id': newClient?.id,
                  'total': reservation.actualPrice,
                  'amount': reservation.totalPrice,
                  'payment_method': reservation.paymentMethod,
                  'start_time': reservation.startTime.toServerDateFormat,
                  'end_time': reservation.finishTime.toServerDateFormat,
                  'CardPaymentTotal': reservation.totalPriceCredit,
                  'CashPaymentTotal': reservation.totalPriceCash,
                  'status': reservation.status.name,
                }
              : <String, dynamic>{
                  'created_by_id': reservation.createdBy,
                  'user_id': reservation.specialistId,
                  'customer_id': newClient?.id,
                  'payment_method': reservation.paymentMethod,
                  'start_time': reservation.startTime.toServerDateFormat,
                  'end_time': reservation.finishTime.toServerDateFormat,
                  'status': reservation.status.name,
                },
        ),
      )
          .then(
        (Response<Map<String, dynamic>> value) {
          // If the reservation is created successfully, update the reservation with the id.
          if (value.isSuccessful) {
            newReservation = Reservation.fromResponse(value.data?['data']);
            logger.i('Reservation created: $newReservation');
          }
        },
      );

      if (response['data'] != null) {
        await Future.wait(<Future<Either<ApiException, void>>>[
          // Add services and packages to the reservation.
          addServicesToReservation(
            reservationId: newReservation?.id.toString() ?? '',
            servicesIds: reservation.services.getIds,
            servicesPackagesIds: reservation.servicesPackage.getIds,
          ),

          // Confirm reservation if it's completed.
          if (reservation.status.isCompleted)
            confirmReservation(newReservation?.id.toString() ?? ''),
        ]);
      }

      return Right<ApiException, Reservation>(newReservation!);
    } on ApiException catch (error) {
      return Left<ApiException, Reservation>(error);
    } catch (error) {
      return Left<ApiException, Reservation>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Update reservation.
  /// - [reservation] is the reservation to be updated.
  ///
  Future<Either<ApiException, Reservation>> updateReservation({
    required Reservation reservation,
    Client? newClient,
  }) async {
    try {
      String? newClientId;

      // Create new client if it is exist & confirm reservation, if it's completed.
      await Future.wait(<Future<void>>[
        if (newClient != null)
          createClient(newClient).then(
            (Either<ApiException, Client> value) => value.fold(
              (ApiException l) => null,
              (Client r) => newClientId = r.id,
            ),
          ),

        // Confirm reservation if it's completed.
        if (reservation.status.isCompleted) confirmReservation(reservation.id),
      ]);

      return await apiBaseHelper
          .post(
            endpoint: '$ordersEndpoint/${reservation.id}',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: FormData.fromMap(<String, dynamic>{
              'user_id': reservation.specialistId,
              if (newClientId != null) 'customer_id': newClientId,
              'total': reservation.actualPrice,
              'amount': reservation.totalPrice,
              'payment_method': reservation.paymentMethod,
              'start_time': reservation.startTime.toServerDateFormat,
              'end_time': reservation.finishTime.toServerDateFormat,
              'CardPaymentTotal': reservation.totalPriceCredit,
              'CashPaymentTotal': reservation.totalPriceCash,
              'status': reservation.status.name,
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) => value.data != null
                ? Right<ApiException, Reservation>(
                    Reservation.fromResponse(value.data?['data']),
                  )
                : Left<ApiException, Reservation>(
                    UnknownException(
                      message: 'Failed to update reservation',
                      url: '$ordersEndpoint/${reservation.id}',
                    ),
                  ),
          );
    } on ApiException catch (error) {
      return Left<ApiException, Reservation>(error);
    } catch (error) {
      return Left<ApiException, Reservation>(
        UnknownException(
          message: error.toString(),
          url: '$ordersEndpoint/${reservation.id}',
        ),
      );
    }
  }

  /// Add services & packages to the reservation.
  /// - [reservationId] is the id of the reservation.
  /// - [servicesIds] is the list of services ids to be added to the reservation.
  /// - [servicesPackagesIds] is the list of services packages ids to be added to the reservation.
  ///
  Future<Either<ApiException, void>> addServicesToReservation({
    required String reservationId,
    required List<String> servicesIds,
    required List<String> servicesPackagesIds,
  }) async {
    try {
      // Variables to update services & packages order count.
      final AppServices appServices = GetIt.I.get<AppServices>();
      final Map<String, int> serviceCounter =
          appServices.userPreferences.serviceCounter;
      final Map<String, int> servicePackageCounter =
          appServices.userPreferences.servicePackageCounter;

      // Update services order count.
      for (final String serviceId in servicesIds) {
        serviceCounter[serviceId] = (serviceCounter[serviceId] ?? 0) + 1;
      }

      // Update services packages order count.
      for (final String servicePackageId in servicesPackagesIds) {
        servicePackageCounter[servicePackageId] =
            (servicePackageCounter[servicePackageId] ?? 0) + 1;
      }

      await Future.wait(<Future<void>>[
        apiBaseHelper.post(
          endpoint: ordersAttach,
          body: jsonEncode(
            <String, dynamic>{
              'order': reservationId,
              'serviceIds': servicesIds,
              'packageIds': servicesPackagesIds,
            },
          ),
        ),

        // Update services & packages order count in the cache.
        appServices.updateUserPreferences(
          appServices.userPreferences.copyWith(
            serviceCounter: serviceCounter,
            servicePackageCounter: servicePackageCounter,
          ),
        ),
      ]);

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: ordersAttach),
      );
    }
  }

  /// Cancel reservation.
  /// - [reservationId] is the id of the reservation to be cancelled.
  Future<Either<ApiException, void>> cancelReservation(
    String reservationId,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: ordersEndpoint,
        body: <String, dynamic>{
          'reservation_id': reservationId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Confirm reservation.
  /// - [reservationId] is the id of the reservation to be confirmed.
  Future<Either<ApiException, void>> confirmReservation(
    String reservationId,
  ) async {
    try {
      return await apiBaseHelper
          .post(
            endpoint: '$ordersConfirm/$reservationId',
          )
          .then(
            (Response<Map<String, dynamic>> value) => value.isSuccessful
                ? const Right<ApiException, void>(null)
                : Left<ApiException, void>(
                    UnknownException(
                      message: 'Failed to confirm reservation',
                      url: '$ordersConfirm/$reservationId',
                    ),
                  ),
          );
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$ordersConfirm/$reservationId',
        ),
      );
    }
  }

  /// Create new client.
  /// - [client] is the client to be created.
  ///
  /// Returns new instance of the client with the id.
  Future<Either<ApiException, Client>> createClient(Client client) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: Endpoints.customers,
        body: FormData.fromMap(<String, dynamic>{
          'first_name': client.name,
          'phone_number': client.phoneNumber,
        }),
      );

      if (response['data'] != null) {
        return Right<ApiException, Client>(
          Client(
            id: response['data']['id'],
            name: response['data']['first_name'],
            phoneNumber: response['data']['phone_number'],
          ),
        );
      }

      return Left<ApiException, Client>(
        UnknownException(
          message: 'Failed to create client',
          url: ordersEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, Client>(error);
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Get all clients.
  Future<Either<ApiException, List<Client>>> getClients() async {
    try {
      final List<Client> clients = <Client>[];
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            Endpoints.customers,
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          clients.add(
            Client(
              id: item['id'],
              name: item['first_name'],
              phoneNumber: item['phone_number'],
            ),
          );
        }
      }
      return Right<ApiException, List<Client>>(clients);
    } on ApiException catch (error) {
      return Left<ApiException, List<Client>>(error);
    } catch (error) {
      return Left<ApiException, List<Client>>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Get clint name by phone number.
  /// - [phoneNumber] is the phone number of the client.
  Future<Either<ApiException, Client>> getClient(String phoneNumber) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        Endpoints.customers,
        queryParameters: <String, dynamic>{
          'phone_number': phoneNumber,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, Client>(Client.fromJson(response));
      } else {
        return Left<ApiException, Client>(
          NotFoundException(
            message: 'Client not found',
            url: ordersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Client>(error);
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }
}
