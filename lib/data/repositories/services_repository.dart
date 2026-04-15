import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/data_sources/local_services_data_source.dart';
import 'package:salon_template/data/extensions/abstract_service_x.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/service_type.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

typedef DeleteServiceResult = ({String message, List<String> deletedPackages});

class ServicesRepository extends AbstractRepository {
  final String servicesEndpoint = Endpoints.services;
  final String packagesEndpoint = Endpoints.packages;
  final String packageServicesEndpoint = Endpoints.packageServices;

  final LocalServicesDataSource _localServicesDataSource =
      LocalServicesDataSource();

  ServicesRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Create new service.
  /// - [service] is the service to be created.
  ///
  /// Returns the id of the service created.
  Future<Either<ApiException, Service>> createService({
    required Service service,
    MultipartFile? image,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: servicesEndpoint,
            body: FormData.fromMap(<String, dynamic>{
              'salon_id': salonId,
              'name': service.name,
              'price': service.price,
              'duration': service.duration.inMinutes,
              'status': service.isActive ? 'active' : 'inactive',
              'description': service.description?.trim(),
              if (image != null) 'image': image,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Service>(
          Service.fromResponse2(response['data']),
        );
      } else {
        return Left<ApiException, Service>(
          UnknownException(message: response['message'], url: servicesEndpoint),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Service>(error);
    } catch (error) {
      return Left<ApiException, Service>(
        UnknownException(message: error.toString(), url: servicesEndpoint),
      );
    }
  }

  /// Create new service package.
  /// - [servicePackage] is the service package to be created.
  ///
  /// Returns the id of the services package created.
  Future<Either<ApiException, ServicesPackage>> createServicePackage({
    required ServicesPackage servicePackage,
    MultipartFile? image,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: packagesEndpoint,
            body: FormData.fromMap(<String, dynamic>{
              'salon_id': salonId,
              'name': servicePackage.name,
              'packages_price': servicePackage.price,
              'duration': servicePackage.duration.inMinutes,
              'status': 'active',
              'description': servicePackage.description?.trim(),
              if (image != null) 'image': image,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        // After creating the package, add the services to the package.
        await addServicesToPackage(
          servicesIds: servicePackage.getServicesIds,
          servicesPackageId: response['data']['id'],
        ).then(
          (Either<ApiException, Map<String, dynamic>> value) => value.fold(
            (ApiException l) => null,
            (Map<String, dynamic> r) => response['data'] = r,
          ),
        );

        return Right<ApiException, ServicesPackage>(
          ServicesPackage.fromResponse(response['data']),
        );
      } else {
        return Left<ApiException, ServicesPackage>(
          UnknownException(message: response['message'], url: packagesEndpoint),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, ServicesPackage>(error);
    } catch (error) {
      return Left<ApiException, ServicesPackage>(
        UnknownException(message: error.toString(), url: packagesEndpoint),
      );
    }
  }

  /// Get all salon services.
  /// - [includesDeleted] is the flag to get all services includes deleted services.
  Future<Either<ApiException, List<Service>>> getAllServices({
    required UserPreferences userPreferences,
    bool includesDeleted = false,
    bool onlyActive = false,
  }) async {
    final EnvManagementService envManagementService =
        EnvManagementService.instance;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        final Either<ApiException, List<Service>> cachedServices =
            await _localServicesDataSource.getCachedServices();
        return cachedServices.fold(
          (ApiException error) => Left<ApiException, List<Service>>(error),
          (List<Service> data) => Right<ApiException, List<Service>>(
            envManagementService.applyServices(data),
          ),
        );
      }

      List<Service> services = <Service>[];

      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: servicesEndpoint)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['services'] != null) {
        for (final Map<String, dynamic> item in response['services']) {
          services.add(
            Service.fromResponse(item).copyWith(
              order: userPreferences.serviceOrder[item['id'].toString()] ?? 0,
              orderCount:
                  userPreferences.serviceCounter[item['id'].toString()] ?? 0,
            ),
          );
        }
      }

      // Sort the services based on the order count or the order.
      services = services.customSort(userPreferences).cast<Service>();

      // Remove the inactive services.
      if (onlyActive) {
        services.removeWhere((Service element) => !element.isActive);
      }

      services = envManagementService.applyServices(services);

      // Cache the services data
      await _localServicesDataSource.cacheServices(services);

      return Right<ApiException, List<Service>>(services);
    } on ApiException catch (error) {
      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, List<Service>> cachedData =
            await _localServicesDataSource.getCachedServices();
        return cachedData.fold(
          (ApiException _) => Left<ApiException, List<Service>>(error),
          (List<Service> cached) => Right<ApiException, List<Service>>(cached),
        );
      }

      return Left<ApiException, List<Service>>(error);
    } catch (error) {
      logger.e('error: $error');
      return Left<ApiException, List<Service>>(
        UnknownException(message: error.toString(), url: servicesEndpoint),
      );
    }
  }

  /// Get all salon services packages.
  /// - [includesDeleted] is the flag to get all services packages includes deleted services packages.
  Future<Either<ApiException, List<ServicesPackage>>> getAllServicesPackages({
    required UserPreferences userPreferences,
    bool includesDeleted = false,
    bool onlyActive = false,
  }) async {
    final EnvManagementService envManagementService =
        EnvManagementService.instance;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        final Either<ApiException, List<ServicesPackage>> cachedPackages =
            await _localServicesDataSource.getCachedServicesPackages();
        return cachedPackages.fold(
          (ApiException error) =>
              Left<ApiException, List<ServicesPackage>>(error),
          (List<ServicesPackage> data) =>
              Right<ApiException, List<ServicesPackage>>(
                envManagementService.applyPackages(data),
              ),
        );
      }
      List<ServicesPackage> services = <ServicesPackage>[];

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: packagesEndpoint,
            // queryParameters: <String, dynamic>{
            //   'includes_deleted': includesDeleted,
            // },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          services.add(
            ServicesPackage.fromResponse(item).copyWith(
              order:
                  userPreferences.servicePackageOrder[item['id'].toString()] ??
                  0,
              orderCount:
                  userPreferences.servicePackageCounter[item['id']
                      .toString()] ??
                  0,
            ),
          );
        }
      }

      // Sort the services packages based on the order count or the order.
      services = services
          .customSort(GetIt.I<UserSettingsCubit>().state.userPreferences)
          .cast<ServicesPackage>();

      // Remove the inactive services packages.
      if (onlyActive) {
        services.removeWhere((ServicesPackage element) => !element.isActive);
      }

      services = envManagementService.applyPackages(services);

      // Cache the services packages data
      await _localServicesDataSource.cacheServicesPackages(services);

      return Right<ApiException, List<ServicesPackage>>(services);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while getting services packages',
        error: error,
        stackTrace: stackTrace,
      );

      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, List<ServicesPackage>> cachedData =
            await _localServicesDataSource.getCachedServicesPackages();
        return cachedData.fold(
          (ApiException _) => Left<ApiException, List<ServicesPackage>>(error),
          (List<ServicesPackage> cached) =>
              Right<ApiException, List<ServicesPackage>>(cached),
        );
      }

      return Left<ApiException, List<ServicesPackage>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting services packages',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<ServicesPackage>>(
        UnknownException(message: error.toString(), url: packagesEndpoint),
      );
    }
  }

  /// Update service.
  /// - [service] is the service to be updated.
  Future<Either<ApiException, Service>> updateService({
    required String serviceId,
    String? name,
    String? description,
    Duration? duration,
    double? price,
    bool? isActive,
    MultipartFile? image,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: '$servicesEndpoint/$serviceId',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: FormData.fromMap(<String, dynamic>{
              if (name != null) 'name': name,
              if (description != null) 'description': description.trim(),
              if (duration != null) 'duration': duration.inMinutes,
              if (price != null) 'price': price,
              if (isActive != null) 'status': isActive ? 'active' : 'inactive',
              if (image != null) 'image': image,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Service>(
          Service.fromResponse2(response['data']),
        );
      } else {
        return Left<ApiException, Service>(
          UnknownException(
            message: response['message'],
            url: '$servicesEndpoint/$serviceId',
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while updating service',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Service>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while updating service',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Service>(
        UnknownException(
          message: error.toString(),
          url: '$servicesEndpoint/$serviceId',
        ),
      );
    }
  }

  /// Update services package.
  /// - [newServicesIds] is the ids of the new services to be added to the package.
  /// - [removedServicesIds] is the ids of the services to be removed from the package.
  ///
  Future<Either<ApiException, ServicesPackage>> updateServicesPackage({
    required String servicesPackageId,
    String? name,
    String? description,
    Duration? duration,
    double? price,
    bool? isActive,
    // List<String>? newServicesIds,
    // List<String>? removedServicesIds,
    List<String>? newServicesIds,
    MultipartFile? image,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            endpoint: '$packagesEndpoint/$servicesPackageId',
            body: FormData.fromMap(<String, dynamic>{
              if (name != null) 'name': name,
              if (description != null) 'description': description.trim(),
              if (duration != null) 'duration': duration.inMinutes,
              if (price != null) 'packages_price': price,
              if (isActive != null) 'status': isActive ? 'active' : 'inactive',
              if (image != null) 'image': image,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        // After updating the package, add the new services to the package.
        // If there are new services to be added.
        if (newServicesIds != null && newServicesIds.isNotEmpty) {
          await addServicesToPackage(
            servicesIds: newServicesIds,
            servicesPackageId: servicesPackageId,
          ).then(
            (Either<ApiException, void> value) =>
                value.fold((ApiException l) => null, (void r) => null),
          );
        }

        return Right<ApiException, ServicesPackage>(
          ServicesPackage.fromResponse(response['data']),
        );
      } else {
        return Left<ApiException, ServicesPackage>(
          UnknownException(
            message: response['message'],
            url: '$packagesEndpoint/$servicesPackageId',
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while updating services package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, ServicesPackage>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while updating services package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, ServicesPackage>(
        UnknownException(
          message: error.toString(),
          url: '$packagesEndpoint/$servicesPackageId',
        ),
      );
    }
  }

  /// Delete service.
  /// - [serviceId] is the id of the service to be deleted.
  /// Returns a backend message and list of deleted/affected package names.
  ///
  Future<Either<ApiException, DeleteServiceResult>> deleteService(
    int serviceId,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .delete(endpoint: '$servicesEndpoint/$serviceId')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // Some backends return delete payload under `data`, others at top-level.
      final Map<String, dynamic> payload =
          response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;

      final dynamic affectedPackagesRaw =
          payload['affected_packages'] ??
          payload['deletedPackages'] ??
          payload['deleted_packages'] ??
          <dynamic>[];

      final String successMessage =
          (payload['message'] ?? response['message'] ?? '').toString().trim();

      final List<String> packageNames = affectedPackagesRaw is List<dynamic>
          ? affectedPackagesRaw.map((item) {
              if (item is Map<String, dynamic>) {
                return (item['name'] ?? item['title'] ?? item['id']).toString();
              }
              return item.toString();
            }).toList()
          : <String>[];

      return Right<ApiException, DeleteServiceResult>((
        message: successMessage,
        deletedPackages: packageNames,
      ));
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while deleting service',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, DeleteServiceResult>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting service',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, DeleteServiceResult>(
        UnknownException(
          message: error.toString(),
          url: '$servicesEndpoint/$serviceId',
        ),
      );
    }
  }

  /// Delete services package.
  /// - [servicesPackageId] is the id of the package to be deleted.
  ///
  Future<Either<ApiException, List<String>>> deletePackage(
    String servicesPackageId,
  ) async {
    try {
      await apiBaseHelper
          .delete(endpoint: '$packagesEndpoint/$servicesPackageId')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // A successful HTTP delete is enough for package deletion flow.
      return const Right<ApiException, List<String>>(<String>[]);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while deleting package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<String>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<String>>(
        UnknownException(
          message: error.toString(),
          url: '$packagesEndpoint/$servicesPackageId',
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
          .get(endpoint: Endpoints.serviceTypes)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          serviceTypes.add(ServiceType.fromJson(item));
        }
      }
      return Right<ApiException, List<ServiceType>>(serviceTypes);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while getting service types',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<ServiceType>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting service types',
        error: error,
        stackTrace: stackTrace,
      );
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
  Future<Either<ApiException, Map<String, dynamic>>> addServicesToPackage({
    required List<String> servicesIds,
    required String servicesPackageId,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: packageServicesEndpoint,
            body: jsonEncode(<String, dynamic>{
              'packageId': servicesPackageId,
              'serviceIds': servicesIds,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Map<String, dynamic>>(response['data']);
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message: response['message'],
            url: packageServicesEndpoint,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while adding services to package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while adding services to package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(
          message: error.toString(),
          url: packageServicesEndpoint,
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
            endpoint: packageServicesEndpoint,
            body: jsonEncode(<String, dynamic>{
              'packageId': servicesPackageId,
              'serviceIds': servicesIds,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: packageServicesEndpoint,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while removing services from package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while removing services from package',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: packageServicesEndpoint,
        ),
      );
    }
  }
}
