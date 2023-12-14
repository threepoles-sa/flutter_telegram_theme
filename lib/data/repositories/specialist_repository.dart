import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/specialist.dart';

class SpecialistRepository extends AbstractRepository {
  final String specialistEndpoint = Endpoints.specialists;
  final String contractEndpoint = Endpoints.contract;
  final String incentiveEndpoint = Endpoints.incentive;

  SpecialistRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.specialistId,
    required super.isUserSpecialist,
  });

  /// Returns a list of specialists for the current salon
  Future<Either<ApiException, List<Specialist>>> getSpecialists() async {
    try {
      final List<Specialist> specialists = <Specialist>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        specialistEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          specialists.add(Specialist.fromJson(item));
        }
      }
      return Right<ApiException, List<Specialist>>(specialists);
    } on ApiException catch (error) {
      return Left<ApiException, List<Specialist>>(error);
    } catch (error) {
      return Left<ApiException, List<Specialist>>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Create new specialist.
  /// - [specialist] is the specialist to be created.
  ///
  /// Returns the id of the specialist.
  Future<Either<ApiException, int>> createSpecialist(
    Specialist specialist,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: specialistEndpoint,
        body: specialist.toJson(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }
      return Left<ApiException, int>(
        UnknownException(
          message: response['message'],
          url: specialistEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Update specialist.
  /// - [specialist] is the specialist to be updated.
  Future<Either<ApiException, void>> updateSpecialist(
    Specialist specialist,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: specialistEndpoint,
        body: specialist.toJson(),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Delete specialist.
  /// - [specialistId] is the id of the specialist to be deleted.
  Future<Either<ApiException, void>> deleteSpecialist(
    String specialistId,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: specialistEndpoint,
        body: <String, dynamic>{
          'specialist_id': specialistId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Get specialist by id.
  /// - [specialistId] is the id of the specialist to be fetched.
  Future<Either<ApiException, Specialist>> getSpecialistById(
    String specialistId,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        specialistEndpoint,
        queryParameters: <String, dynamic>{
          'specialist_id': specialistId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, Specialist>(
          Specialist.fromJson(response['data']),
        );
      } else {
        return Left<ApiException, Specialist>(
          UnknownException(
            message: 'No specialist found with id $specialistId',
            url: specialistEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Specialist>(error);
    } catch (error) {
      return Left<ApiException, Specialist>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Check if specialist is exist.
  /// - [phoneNumber] is the phone number of the specialist.
  Future<Either<ApiException, bool>> isSpecialistExist(
    String phoneNumber,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        specialistEndpoint,
        queryParameters: <String, dynamic>{
          'phone_number': phoneNumber,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return const Right<ApiException, bool>(true);
      } else {
        return const Right<ApiException, bool>(false);
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Update account password.
  /// - [specialistId] is the id of the specialist to be updated. If null, the current specialist id will be used.
  /// - [password] is the new password.
  Future<Either<ApiException, void>> updateAccountPassword({
    required String password,
    String? specialistId,
  }) async {
    try {
      await apiBaseHelper.put(
        endpoint: specialistEndpoint,
        body: <String, dynamic>{
          'specialist_id': specialistId ?? this.specialistId,
          'password': password,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Update account availability status.
  /// - [specialistId] is the id of the specialist to be updated. If null, the current specialist id will be used.
  /// - [isAvailable] is the new availability status.
  Future<Either<ApiException, void>> updateAccountAvailability({
    required bool isAvailable,
    String? specialistId,
  }) async {
    try {
      await apiBaseHelper.put(
        endpoint: specialistEndpoint,
        body: <String, dynamic>{
          'specialist_id': specialistId ?? this.specialistId,
          'is_available': isAvailable,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /// Update account account switch status.
  /// - [specialistId] is the id of the specialist to be updated. If null, the current specialist id will be used.
  /// - [canSwitch] is the new switch status.
  /// - [deviceID] is the device id of the specialist.
  Future<Either<ApiException, void>> updateAccountSwitch({
    required bool canSwitch,
    required String deviceID,
    String? specialistId,
  }) async {
    try {
      await apiBaseHelper.put(
        endpoint: specialistEndpoint,
        body: <String, dynamic>{
          'specialist_id': specialistId ?? this.specialistId,
          'can_switch': canSwitch,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: specialistEndpoint),
      );
    }
  }

  /*
  * All contracts & incentives methods
  * */

  /// Get all contracts of the specialist.
  /// - [specialistId] is the id of the specialist to be fetched. If null, the current specialist id will be used.
  Future<Either<ApiException, List<Contract>>> getSpecialistContracts({
    String? specialistId,
  }) async {
    try {
      final List<Contract> contracts = <Contract>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        contractEndpoint,
        queryParameters: <String, dynamic>{
          'specialist_id': specialistId ?? this.specialistId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          contracts.add(Contract.fromMap(item));
        }
      }
      return Right<ApiException, List<Contract>>(contracts);
    } on ApiException catch (error) {
      return Left<ApiException, List<Contract>>(error);
    } catch (error) {
      return Left<ApiException, List<Contract>>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Get all contracts.
  ///
  /// Returns a list of [Contract], for all specialists.
  Future<Either<ApiException, List<Contract>>> getAllContracts() async {
    try {
      final List<Contract> contracts = <Contract>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        contractEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          contracts.add(Contract.fromMap(item));
        }
      }
      return Right<ApiException, List<Contract>>(contracts);
    } on ApiException catch (error) {
      return Left<ApiException, List<Contract>>(error);
    } catch (error) {
      return Left<ApiException, List<Contract>>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Get all incentives of the specialist.
  /// - [specialistId] is the id of the specialist to be fetched. If null, the current specialist id will be used.
  Future<Either<ApiException, List<Incentive>>> getIncentives({
    String? specialistId,
  }) async {
    try {
      final List<Incentive> incentives = <Incentive>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        incentiveEndpoint,
        queryParameters: <String, dynamic>{
          'specialist_id': specialistId ?? this.specialistId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          incentives.add(Incentive.fromJson(item));
        }
      }
      return Right<ApiException, List<Incentive>>(incentives);
    } on ApiException catch (error) {
      return Left<ApiException, List<Incentive>>(error);
    } catch (error) {
      return Left<ApiException, List<Incentive>>(
        UnknownException(message: error.toString(), url: incentiveEndpoint),
      );
    }
  }

  /// Create new incentives.
  /// - [incentives] is the list of incentives to be created.
  ///
  /// Returns the id of the incentive.
  Future<Either<ApiException, int>> createIncentives(
    List<Incentive> incentives,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: incentiveEndpoint,
        body: incentives.map((Incentive e) => e.toJson()).toList(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }
      return Left<ApiException, int>(
        UnknownException(
          message: response['message'],
          url: incentiveEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: incentiveEndpoint),
      );
    }
  }

  /// Create new contract.
  /// - [contract] is the contract to be created.
  ///
  /// Returns the id of the contract.
  Future<Either<ApiException, int>> createContract(
    Contract contract,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: contractEndpoint,
        body: contract.toMap(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }
      return Left<ApiException, int>(
        UnknownException(
          message: response['message'],
          url: contractEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Cancel contract.
  /// - [contractId] is the id of the contract to be cancelled.
  Future<Either<ApiException, void>> cancelContract(
    String contractId,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: contractEndpoint,
        body: <String, dynamic>{
          'contract_id': contractId,
        },
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Cancel incentive.
  /// - [incentiveId] is the id of the incentive to be cancelled.
  Future<Either<ApiException, void>> cancelIncentive(
    String incentiveId,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: incentiveEndpoint,
        body: <String, dynamic>{
          'incentive_id': incentiveId,
        },
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: incentiveEndpoint),
      );
    }
  }
}
