import 'dart:convert';

import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/services_package.dart';

class ServicesRepository extends AbstractRepository {
  final String servicesEndpoint = Endpoints.services;
  final String servicesPackageEndpoint = Endpoints.packageServices;

  ServicesRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Create new service.
  /// - [service] is the service to be created.
  ///
  /// Returns the id of the service created.
  Future<Either<ApiException, String>> createService(Service service) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: servicesEndpoint,
            body: FormData.fromMap(<String, dynamic>{
              'salon_id': salonId,
              'name': service.name,
              'price': service.price,
              'avg_time': service.time,
              'status': 'active',
              'desc': 'desc',
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return Right<ApiException, String>(response['data']['id']);
      } else {
        return Left<ApiException, String>(
          UnknownException(
            message: response['message'],
            url: servicesEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, String>(error);
    } catch (error) {
      return Left<ApiException, String>(
        UnknownException(message: error.toString(), url: servicesEndpoint),
      );
    }
  }

  /// Create new service package.
  /// - [servicePackage] is the service package to be created.
  ///
  /// Returns the id of the services package created.
  Future<Either<ApiException, String>> createServicePackage(
    ServicesPackage servicePackage,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: servicesPackageEndpoint,
            body: servicePackage.toMap(),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        // After creating the package, add the services to the package.
        await addServicesToPackage(
          servicesIds: servicePackage.servicesIds,
          servicesPackageId: response['data']['id'],
        ).then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) => null,
            (void r) => null,
          ),
        );

        return Right<ApiException, String>(response['data']['id']);
      } else {
        return Left<ApiException, String>(
          UnknownException(
            message: response['message'],
            url: servicesPackageEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, String>(error);
    } catch (error) {
      return Left<ApiException, String>(
        UnknownException(
          message: error.toString(),
          url: servicesPackageEndpoint,
        ),
      );
    }
  }

  /// Get all salon services.
  /// - [includesDeleted] is the flag to get all services includes deleted services.
  Future<Either<ApiException, List<Service>>> getAllServices({
    bool includesDeleted = false,
  }) async {
    try {
      final List<Service> services = <Service>[];

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            servicesEndpoint,
            // queryParameters: <String, dynamic>{
            //   'includes_deleted': includesDeleted,
            // },
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          services.add(Service.fromMap(item));
        }
      }
      return Right<ApiException, List<Service>>(services);
    } on ApiException catch (error) {
      return Left<ApiException, List<Service>>(error);
    } catch (error) {
      return Left<ApiException, List<Service>>(
        UnknownException(message: error.toString(), url: servicesEndpoint),
      );
    }
  }

  /// Get all salon services packages.
  /// - [includesDeleted] is the flag to get all services packages includes deleted services packages.
  Future<Either<ApiException, List<ServicesPackage>>> getAllServicesPackages({
    bool includesDeleted = false,
  }) async {
    try {
      final List<ServicesPackage> services = <ServicesPackage>[];

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            servicesPackageEndpoint,
            // queryParameters: <String, dynamic>{
            //   'includes_deleted': includesDeleted,
            // },
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          services.add(ServicesPackage.fromMap(item));
        }
      }
      return Right<ApiException, List<ServicesPackage>>(services);
    } on ApiException catch (error) {
      return Left<ApiException, List<ServicesPackage>>(error);
    } catch (error) {
      return Left<ApiException, List<ServicesPackage>>(
        UnknownException(
          message: error.toString(),
          url: servicesPackageEndpoint,
        ),
      );
    }
  }

  /// Update service.
  /// - [service] is the service to be updated.
  Future<Either<ApiException, void>> updateService(Service service) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .put(
            endpoint: '$servicesEndpoint/${service.id}',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: FormData.fromMap(<String, dynamic>{
              'name': service.name,
              'price': service.price,
              'avg_time': service.time,
              'status': service.isActive ? 'active' : 'inactive',
              'desc': 'desc',
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$servicesEndpoint/${service.id}',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$servicesEndpoint/${service.id}',
        ),
      );
    }
  }

  /// Update services package.
  /// - [servicesPackage] is the services package to be updated.
  Future<Either<ApiException, void>> updateServicesPackage(
    ServicesPackage servicesPackage,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .put(
            endpoint: '$servicesPackageEndpoint/${servicesPackage.id}',
            body: servicesPackage.toMap(),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$servicesPackageEndpoint/${servicesPackage.id}',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$servicesPackageEndpoint/${servicesPackage.id}',
        ),
      );
    }
  }

  /// Delete service.
  /// - [serviceId] is the id of the service to be deleted.
  ///
  Future<Either<ApiException, void>> deleteService(int serviceId) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .delete(
            endpoint: '$servicesEndpoint/$serviceId',
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$servicesEndpoint/$serviceId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$servicesEndpoint/$serviceId',
        ),
      );
    }
  }

  /// Delete services package.
  /// - [servicesPackageId] is the id of the services package to be deleted.
  ///
  Future<Either<ApiException, void>> deleteServicesPackage(
    int servicesPackageId,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .delete(
            endpoint: '$servicesPackageEndpoint/$servicesPackageId',
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$servicesPackageEndpoint/$servicesPackageId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$servicesPackageEndpoint/$servicesPackageId',
        ),
      );
    }
  }

  /// Get all available [ServiceType]s.
  ///
  Future<Either<ApiException, List<ServiceType>>> getServiceTypes() async {
    try {
      final List<ServiceType> serviceTypes = <ServiceType>[];

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            Endpoints.serviceTypes,
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          serviceTypes.add(ServiceType.fromJson(item));
        }
      }
      return Right<ApiException, List<ServiceType>>(serviceTypes);
    } on ApiException catch (error) {
      return Left<ApiException, List<ServiceType>>(error);
    } catch (error) {
      return Left<ApiException, List<ServiceType>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.serviceTypes,
        ),
      );
    }
  }

  /// Add services to package.
  /// - [servicesIds] is the ids of the services to be added to the package.
  /// - [servicesPackageId] is the id of the package to add the services to.
  Future<Either<ApiException, void>> addServicesToPackage({
    required List<String> servicesIds,
    required String servicesPackageId,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: servicesPackageEndpoint,
            body: jsonEncode(<String, dynamic>{
              'packageId': servicesPackageId,
              'serviceIds': servicesIds,
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$servicesPackageEndpoint/$servicesPackageId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$servicesPackageEndpoint/$servicesPackageId',
        ),
      );
    }
  }

  /// Remove services from package.
  /// - [servicesIds] is the ids of the services to be removed from the package.
  /// - [servicesPackageId] is the id of the package to remove the services from.
  Future<Either<ApiException, void>> removeServicesFromPackage({
    required List<String> servicesIds,
    required String servicesPackageId,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: '$servicesPackageEndpoint/$servicesPackageId',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: jsonEncode(<String, List<String>>{
              'serviceIds': servicesIds,
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$servicesPackageEndpoint/$servicesPackageId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$servicesPackageEndpoint/$servicesPackageId',
        ),
      );
    }
  }
}
