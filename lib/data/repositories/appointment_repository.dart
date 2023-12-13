import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/appointment_filter.dart';
import 'package:salon_template/data/models/client.dart';

class AppointmentRepository extends AbstractRepository {
  final String appointmentEndpoint = Endpoints.appointments;
  final String appointmentCreate = '${Endpoints.appointments}/create';
  final String appointmentAccept = '${Endpoints.appointments}/accept';
  final String appointmentCancel = '${Endpoints.appointments}/cancel';

  AppointmentRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.specialistId,
    required super.isUserSpecialist,
  });

  /// Returns a list of appointments for the current user either is a specialist or a user.
  /// - [appointmentFilter] is an optional parameter to filter the appointments.
  ///
  Future<Either<ApiException, List<Appointment>>> getAppointment({
    AppointmentFilter? appointmentFilter,
  }) async {
    try {
      final List<Appointment> appointments = <Appointment>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        appointmentEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
          'specialist_id': specialistId,
          'is_specialist': isUserSpecialist,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          appointments.add(Appointment.fromMap(item));
        }
      }
      return Right<ApiException, List<Appointment>>(appointments);
    } on ApiException catch (error) {
      return Left<ApiException, List<Appointment>>(error);
    } catch (error) {
      return Left<ApiException, List<Appointment>>(
        UnknownException(message: error.toString(), url: appointmentEndpoint),
      );
    }
  }

  /// Book new appointment.
  /// - [appointment] is the appointment to be booked.
  ///
  /// Returns the id of the appointment.
  Future<Either<ApiException, int>> bookAppointment(
    Appointment appointment,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: appointmentCreate,
        body: appointment.toJson(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }

      return const Right<ApiException, int>(-1);
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: appointmentEndpoint),
      );
    }
  }

  /// Accept appointment.
  /// - [appointmentId] is the id of the appointment to be accepted.
  Future<Either<ApiException, void>> acceptAppointment(
    String appointmentId,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: appointmentEndpoint,
        body: <String, dynamic>{
          'appointment_id': appointmentId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: appointmentEndpoint),
      );
    }
  }

  /// Cancel appointment.
  /// - [appointmentId] is the id of the appointment to be cancelled.
  Future<Either<ApiException, void>> cancelAppointment(
    String appointmentId,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: appointmentEndpoint,
        body: <String, dynamic>{
          'appointment_id': appointmentId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: appointmentEndpoint),
      );
    }
  }

  /// Confirm appointment.
  /// - [appointmentId] is the id of the appointment to be confirmed.
  Future<Either<ApiException, void>> confirmAppointment(
    String appointmentId,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: appointmentEndpoint,
        body: <String, dynamic>{
          'appointment_id': appointmentId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: appointmentEndpoint),
      );
    }
  }

  /// Get clint name by phone number.
  /// - [phoneNumber] is the phone number of the client.
  Future<Either<ApiException, Client>> getClient(String phoneNumber) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        Endpoints.clients,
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
            url: appointmentEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Client>(error);
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: appointmentEndpoint),
      );
    }
  }
}
