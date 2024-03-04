import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/reservation.dart';

class ReservationRepository extends AbstractRepository {
  final String reservationEndpoint = Endpoints.reservations;
  final String reservationCreate = '${Endpoints.reservations}/create';
  final String reservationAccept = '${Endpoints.reservations}/accept';
  final String reservationCancel = '${Endpoints.reservations}/cancel';

  ReservationRepository({
    required super.apiBaseHelper,
    required super.isUserSpecialist,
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
      final Map<String, dynamic> response = await apiBaseHelper.get(
        reservationEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
          'is_specialist': isUserSpecialist,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          reservations.add(Reservation.fromMap(item));
        }
      }
      return Right<ApiException, List<Reservation>>(reservations);
    } on ApiException catch (error) {
      return Left<ApiException, List<Reservation>>(error);
    } catch (error) {
      return Left<ApiException, List<Reservation>>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
      );
    }
  }

  /// Book new reservation.
  /// - [reservation] is the reservation to be booked.
  ///
  /// Returns the id of the reservation.
  Future<Either<ApiException, int>> bookReservation(
    Reservation reservation,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: reservationCreate,
        body: reservation.toJson(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }

      return const Right<ApiException, int>(-1);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
      );
    }
  }

  /// Accept reservation.
  /// - [reservationId] is the id of the reservation to be accepted.
  Future<Either<ApiException, void>> acceptReservation(
    String reservationId,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: reservationEndpoint,
        body: <String, dynamic>{
          'reservation_id': reservationId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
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
        endpoint: reservationEndpoint,
        body: <String, dynamic>{
          'reservation_id': reservationId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
      );
    }
  }

  /// Confirm reservation.
  /// - [reservationId] is the id of the reservation to be confirmed.
  Future<Either<ApiException, void>> confirmReservation(
    String reservationId,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: reservationEndpoint,
        body: <String, dynamic>{
          'reservation_id': reservationId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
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
        return Right<ApiException, Client>(Client.fromJson(response));
      }

      return Left<ApiException, Client>(
        UnknownException(
          message: 'Failed to create client',
          url: reservationEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, Client>(error);
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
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
        UnknownException(message: error.toString(), url: reservationEndpoint),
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
            url: reservationEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Client>(error);
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: reservationEndpoint),
      );
    }
  }
}
