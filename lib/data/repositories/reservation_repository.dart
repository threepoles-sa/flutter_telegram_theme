import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/data_sources/local_reservation_data_source.dart';
import 'package:salon_template/data/extensions/abstract_service_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/reservation_list_x.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/referenceable_order_item.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:timezone/timezone.dart' as tz;

class ReservationRepository extends AbstractRepository {
  final String ordersEndpoint = Endpoints.orders;
  final String ordersFilterEndpoint = '${Endpoints.orders}/filter';
  final String ordersAttach = '${Endpoints.orders}/attach';
  final String ordersDetach = '${Endpoints.orders}/detach';
  final String ordersCancel = '${Endpoints.orders}/cancel';
  final String ordersConfirm = '${Endpoints.orders}/confirm';

  DateTime Function(String)?
  get getSalonLocalTimeFromUtc => (String utcDateTime) {
    final String? salonCountryCode = GetIt.I<AppServices>().salon?.countryCode;
    final ITimezoneService timezoneService = GetIt.I<ITimezoneService>();

    final DateTime? utc = timezoneService.parseServerTimeToUtc(utcDateTime);
    if (utc == null) {
      // Keep previous behavior as a last resort.
      try {
        return DateTime.parse(utcDateTime).toLocal();
      } catch (_) {
        return DateTime.now();
      }
    }

    if (salonCountryCode == null) {
      return utc.toLocal();
    }

    // IMPORTANT: return the TZDateTime so the instance carries the salon timezone.
    return timezoneService.utcToLocalTime(utc, salonCountryCode);
  };

  final LocalReservationDataSource _localReservationDataSource =
      LocalReservationDataSource();

  ReservationRepository({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  // Format a DateTime to server timezone-aware string using the salon timezone.
  String _formatToServerTimezone(DateTime dt) {
    final String? salonCountryCode = GetIt.I<AppServices>().salon?.countryCode;
    final ITimezoneService timezoneService = GetIt.I<ITimezoneService>();

    if (salonCountryCode == null) {
      // Fallback: use UTC formatting from extension
      return dt.toUtc().toServerDateTimeOnlyFormat;
    }

    final tz.Location location = timezoneService.getLocationForCountry(
      salonCountryCode,
    );

    // Construct a TZDateTime in the salon's timezone using local datetime components.
    final tz.TZDateTime salonLocal = tz.TZDateTime(
      location,
      dt.year,
      dt.month,
      dt.day,
      dt.hour,
      dt.minute,
      dt.second,
      dt.millisecond,
      dt.microsecond,
    );

    return timezoneService.formatToServerTime(salonLocal);
  }

  /// Returns a list of reservations for the current user either is a specialist or a user.
  /// - [oldQueryList] is an optional parameter to get the next page of the reservations.
  /// - [filterData] is an optional parameter to filter the reservations.
  ///
  Future<Either<ApiException, QueryList<Reservation>>> getReservations({
    bool loadAll = false,
    QueryList<Reservation>? oldQueryList,
    FilterData? filterData,
  }) async {
    Future<Either<ApiException, QueryList<Reservation>>>
    loadCachedReservations() async {
      final Either<ApiException, QueryList<Reservation>> cachedReservations =
          await _localReservationDataSource.getCachedReservations();

      return cachedReservations.fold(
        (ApiException l) => Left<ApiException, QueryList<Reservation>>(l),
        (QueryList<Reservation> r) {
          final List<Reservation> newReservationList = <Reservation>[];

            for (final Reservation element in r.data) {
              newReservationList.add(
                element.copyWith(
                  services: element.services.getServicesByOrderItems(
                    element.orderItems,
                    fallbackServices: element.services,
                  ),
                  servicesPackage: element.servicesPackage
                      .getServicesPackagesByOrderItems(
                        element.orderItems,
                        fallbackPackages: element.servicesPackage,
                      ),
                ),
              );
            }

          final List<Reservation> filteredReservations = filterData != null
              ? newReservationList.filterReservation(filterData)
              : newReservationList;

          final QueryList<Reservation> filteredQueryList = r.copyWith(
            data: filteredReservations,
          );
          return Right<ApiException, QueryList<Reservation>>(filteredQueryList);
        },
      );
    }

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        return await loadCachedReservations();
      }
      QueryList<Reservation> newQueryList =
          oldQueryList ?? const QueryList<Reservation>(data: <Reservation>[]);

      final Map<String, dynamic> queryParameters = <String, dynamic>{
        if (filterData?.isDateFilterNotEmpty ?? false) ...<String, dynamic>{
          'start_time': filterData!.startDate!.toLocalServerDateOnlyFormat,
          'end_time':
              (filterData.endDate ??
                      filterData.startDate?.add(const Duration(days: 1)))
                  ?.toLocalServerDateOnlyFormat,
        },
        ...<String, dynamic>{
          if (filterData?.paymentMethods != null)
            for (
              int index = 0;
              index < filterData!.paymentMethods.length;
              index++
            )
              'payment[$index]': filterData.paymentMethods[index].name,
        },
        ...<String, dynamic>{
          if (filterData?.specialistsIds != null)
            for (
              int index = 0;
              index < filterData!.specialistsIds.length;
              index++
            )
              'specialist[$index]': filterData.specialistsIds[index],
        },
        ...<String, dynamic>{
          if (filterData?.servicesIds != null)
            for (int index = 0; index < filterData!.servicesIds.length; index++)
              'service[$index]': filterData.servicesIds[index],
        },
        ...<String, dynamic>{
          if (filterData?.servicesPackageIds != null)
            for (
              int index = 0;
              index < filterData!.servicesPackageIds.length;
              index++
            )
              'package[$index]': filterData.servicesPackageIds[index],
        },
        ...<String, dynamic>{
          if (filterData?.statuses != null)
            for (int index = 0; index < filterData!.statuses.length; index++)
              'status[$index]': filterData.statuses[index].isCanceled
                  ? 'cancelled'
                  : filterData.statuses[index].isCompleted
                  ? 'paid'
                  : 'pending',
        },
      };

      final Map<String, dynamic> body = <String, dynamic>{
        if (filterData?.sortBy != null) ...<String, dynamic>{
          'sort_by': filterData?.sortBy?.isCost ?? false
              ? 'amount'
              : 'start_time',
          'sort_order': (filterData?.sortBy?.isDescending ?? false)
              ? 'desc'
              : 'asc',
        },
      };

      // If loadAll is true and this is the first page, fetch all pages
      if (loadAll && oldQueryList == null) {
        // Step 1: Load first page to get total pages
        final Map<String, dynamic> firstPageResponse = await apiBaseHelper
            .post(
              endpoint: ordersFilterEndpoint,
              queryParameters: <String, dynamic>{
                AppStrings.perPage: kPerPage,
                AppStrings.page: 1,
                ...queryParameters,
              },
              body: body,
            )
            .then(
              (Response<dynamic> value) => value.data ?? <String, dynamic>{},
            );

        if (firstPageResponse['data'] == null) {
          return Right<ApiException, QueryList<Reservation>>(newQueryList);
        }

        // Parse first page
        newQueryList = QueryList<Reservation>.fromResponse(
          firstPageResponse,
          (Map<String, dynamic> p0) => Reservation.fromResponse(
            p0,
            parseDateTime: getSalonLocalTimeFromUtc,
          ),
        );

        // Check if there are more pages by reading meta from response
        final int totalPages =
            (firstPageResponse['meta']?['pagination']?['totalPages'] as int?) ??
            1;
        if (totalPages > 1) {
          // Step 2: Load remaining pages by calculating per page sequentially
          final int perPage = kPerPage * totalPages;
          final Map<String, dynamic> allReservationResponse =
              await apiBaseHelper
                  .post(
                    endpoint: ordersFilterEndpoint,
                    queryParameters: <String, dynamic>{
                      AppStrings.perPage: perPage,
                      AppStrings.page: 1,
                      ...queryParameters,
                    },
                    body: body,
                  )
                  .then(
                    (Response<dynamic> value) =>
                        value.data ?? <String, dynamic>{},
                  );

          if (allReservationResponse['data'] == null) {
            return Right<ApiException, QueryList<Reservation>>(newQueryList);
          }

          // Combine all reservations. The API may return either:
          // - a flat list of reservation objects in `data`, or
          // - a list of page objects where each page has its own `data`.
          final List<Reservation> allReservations = <Reservation>[];

          final dynamic dataNode = allReservationResponse['data'];
          if (dataNode is List) {
            // Check first element to determine structure
            if (dataNode.isNotEmpty && dataNode.first is Map<String, dynamic>) {
              // Flat list of reservations
              for (final dynamic item in dataNode) {
                allReservations.add(
                  Reservation.fromResponse(
                    item as Map<String, dynamic>,
                    parseDateTime: getSalonLocalTimeFromUtc,
                  ),
                );
              }
            } else {
              // If list contains page-like maps, iterate pages
              for (final dynamic pageObj in dataNode) {
                if (pageObj is Map<String, dynamic> &&
                    pageObj['data'] is List) {
                  for (final dynamic item in pageObj['data'] as List) {
                    allReservations.add(
                      Reservation.fromResponse(
                        item as Map<String, dynamic>,
                        parseDateTime: getSalonLocalTimeFromUtc,
                      ),
                    );
                  }
                }
              }
            }
          }

          // Prepend any reservations from the initially fetched first page
          // and avoid duplicates by reservation id (preserve order: first page then remaining).
          final Set<String?> seenIds = <String?>{};
          final List<Reservation> combined = <Reservation>[];

          // Add first page items and record ids
          for (final Reservation r in newQueryList.data) {
            combined.add(r);
            seenIds.add(r.id);
          }

          // Add remaining reservations only if id not already present
          for (final Reservation r in allReservations) {
            if (!seenIds.contains(r.id)) {
              combined.add(r);
              seenIds.add(r.id);
            }
          }

          // Update newQueryList with deduplicated combined reservations
          newQueryList = newQueryList.copyWith(
            data: combined,
            currentPage: totalPages,
          );
        }

        // Cache all reservations
        await _localReservationDataSource.cacheReservations(
          newQueryList,
          isHaveFilter: filterData != null && filterData.isNotEmpty,
        );
      } else {
        // Normal pagination mode (not loadAll)
        final Map<String, dynamic> response = await apiBaseHelper
            .post(
              endpoint: ordersFilterEndpoint,
              queryParameters: <String, dynamic>{
                AppStrings.perPage: kPerPage,
                if (oldQueryList?.isNotLastPage ?? false)
                  AppStrings.page: (oldQueryList?.currentPage ?? 0) + 1,
                ...queryParameters,
              },
              body: body,
            )
            .then(
              (Response<dynamic> value) => value.data ?? <String, dynamic>{},
            );

        if (response['data'] != null) {
          newQueryList = oldQueryList == null
              ? QueryList<Reservation>.fromResponse(
                  response,
                  (Map<String, dynamic> p0) => Reservation.fromResponse(
                    p0,
                    parseDateTime: getSalonLocalTimeFromUtc,
                  ),
                )
              : oldQueryList.nextPage(
                  json: response,
                  fromJson: (Map<String, dynamic> p0) =>
                      Reservation.fromResponse(
                        p0,
                        parseDateTime: getSalonLocalTimeFromUtc,
                      ),
                );

          // Cache reservations locally only when loading the first page
          await _localReservationDataSource.cacheReservations(
            newQueryList,
            isHaveFilter: filterData != null && filterData.isNotEmpty,
          );
        }
      }

      // IMPORTANT: When paginating we must NOT remap previously processed
      // reservations again, because some of the helper methods that derive
      // services / packages from orderItems may mutate (consume / clear)
      // the provided orderItems list internally. Re-processing the already
      // mapped objects caused their orderItems to appear empty in the UI
      // after loading more pages.
      final List<Reservation> newReservationList = <Reservation>[];

      final int previouslyLoadedCount = oldQueryList?.data.length ?? 0;
      final bool isPaginating =
          oldQueryList != null && previouslyLoadedCount > 0;

      if (isPaginating) {
        // Keep previously loaded reservations EXACTLY as they are to preserve orderItems.
        newReservationList.addAll(
          newQueryList.data.take(previouslyLoadedCount),
        );

        // Only map services / packages for the newly fetched slice.
        for (final Reservation element in newQueryList.data.skip(
          previouslyLoadedCount,
        )) {
          // Work on a defensive copy of orderItems in case downstream helpers mutate it.
          final List<ReferenceableOrderItem> orderItemsCopy =
              List<ReferenceableOrderItem>.from(element.orderItems);
          newReservationList.add(
            element.copyWith(
              services: element.services.getServicesByOrderItems(
                orderItemsCopy,
                fallbackServices: element.services,
              ),
              servicesPackage: element.servicesPackage
                  .getServicesPackagesByOrderItems(
                    orderItemsCopy,
                    fallbackPackages: element.servicesPackage,
                  ),
            ),
          );
        }
      } else {
        // First page: map everything.
        for (final Reservation element in newQueryList.data) {
          final List<ReferenceableOrderItem> orderItemsCopy =
              List<ReferenceableOrderItem>.from(element.orderItems);
          newReservationList.add(
            element.copyWith(
              services: element.services.getServicesByOrderItems(
                orderItemsCopy,
                fallbackServices: element.services,
              ),
              servicesPackage: element.servicesPackage
                  .getServicesPackagesByOrderItems(
                    orderItemsCopy,
                    fallbackPackages: element.servicesPackage,
                  ),
            ),
          );
        }
      }

      final QueryList<Reservation> assignedQueryList = newQueryList.copyWith(
        data: newReservationList,
      );
      return Right<ApiException, QueryList<Reservation>>(assignedQueryList);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Get reservation error: $error',
        error: error,
        stackTrace: stackTrace,
      );

      if (error is NoInternetConnection || error is TimeoutException) {
        return loadCachedReservations();
      }

      return Left<ApiException, QueryList<Reservation>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Get reservation error: $error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, QueryList<Reservation>>(
        UnknownException(message: error.toString(), url: ordersFilterEndpoint),
      );
    }
  }

  /// Get reservation by id.
  /// - [reservationId] is the id of the reservation.
  Future<Either<ApiException, Reservation>> getReservation(
    String reservationId,
  ) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localReservationDataSource.getCachedReservation(
          reservationId,
        );
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: '$ordersEndpoint/$reservationId')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Reservation>(
          Reservation.fromResponse(
            response['data'],
            parseDateTime: getSalonLocalTimeFromUtc,
          ),
        );
      }

      return Left<ApiException, Reservation>(
        NotFoundException(
          message: 'Reservation not found',
          url: '$ordersEndpoint/$reservationId',
        ),
      );
    } on ApiException catch (error) {
      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, Reservation> cachedData =
            await _localReservationDataSource.getCachedReservation(
              reservationId,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, Reservation>(error),
          (Reservation cached) => Right<ApiException, Reservation>(cached),
        );
      }

      return Left<ApiException, Reservation>(error);
    } catch (error) {
      return Left<ApiException, Reservation>(
        UnknownException(
          message: error.toString(),
          url: '$ordersEndpoint/$reservationId',
        ),
      );
    }
  }

  /// Book new reservation.
  /// - [reservation] is the reservation to be booked.
  /// - [payViaNearpay] Whether to pay via Nearpay, If true, the reservation will be created but not confirmed.
  ///
  /// Returns the id of the reservation.

  Future<Either<ApiException, Tuple2<Reservation, Client?>>> createReservation({
    required Reservation reservation,
    Client? client,
    bool payViaNearpay = false,
  }) async {
    Client? newClient;
    Reservation? newReservation;

    try {
      // First check if the client exists. if there is no client with the same phone number, create a new client.
      if (client != null) {
        if (client.id.isNotBlank) {
          newClient = client;
        } else {
          final Either<ApiException, Client> clientResult = await createClient(
            client,
          );
          ApiException? clientError;
          clientResult.fold(
            (ApiException l) => clientError = l,
            (Client r) => newClient = r,
          );

          // If client creation failed, return the error immediately.
          if (clientError != null) {
            return Left<ApiException, Tuple2<Reservation, Client?>>(
              clientError!,
            );
          }
        }
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: ordersEndpoint,
            body: FormData.fromMap(
              reservation.status.isCompleted
                  ? <String, dynamic>{
                      // 'status': reservation.status.name,
                      'created_by_id': reservation.createdBy,
                      'user_id': reservation.specialistId,
                      'customer_id': newClient?.id,
                      'total': reservation.actualPrice,
                      'amount': reservation.totalPrice,
                      'payment_method': reservation.paymentMethod.name,
                      'start_time': _formatToServerTimezone(
                        reservation.startTime,
                      ),
                      'end_time': _formatToServerTimezone(
                        reservation.finishTime,
                      ),
                      'CardPaymentTotal': reservation.totalPriceCredit,
                      'CashPaymentTotal': reservation.totalPriceCash,
                    }
                  : <String, dynamic>{
                      // 'status': reservation.status.name,
                      'created_by_id': reservation.createdBy,
                      'user_id': reservation.specialistId,
                      'customer_id': newClient?.id,
                      // 'payment_method': reservation.paymentMethod.name,
                      'start_time': _formatToServerTimezone(
                        reservation.startTime,
                      ),
                      'end_time': _formatToServerTimezone(
                        reservation.finishTime,
                      ),
                      'CardPaymentTotal': reservation.totalPriceCredit,
                      'CashPaymentTotal': reservation.totalPriceCash,
                    },
            ),
          )
          .then((Response<dynamic> value) {
            // If the reservation is created successfully, update the reservation with the id.
            if (value.isSuccessful) {
              newReservation = Reservation.fromResponse(
                value.data?['data'],
                parseDateTime: getSalonLocalTimeFromUtc,
              );
              logger.i('Reservation created: $newReservation');
            }

            return value.data;
          });

      if (response['data'] != null) {
        // First, add services and packages to the reservation.
        await addServicesToReservation(
          reservationId: newReservation?.id.toString() ?? '',
          servicesIds: reservation.services.ids,
          servicesPackagesIds: reservation.servicesPackage.ids,
        );

        // Then confirm reservation if it's completed and not paying via Nearpay.
        if (reservation.status.isCompleted && !payViaNearpay) {
          await confirmReservation(newReservation?.id.toString() ?? '').then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => null,
              (void r) => newReservation = newReservation?.copyWith(
                status: ElementStatus.completed,
              ),
            ),
          );
        }

        // Finally, retrieve the reservation again to get the updated data.
        await getReservation(newReservation?.id.toString() ?? '').then(
          (Either<ApiException, Reservation> value) => value.fold(
            (ApiException l) => null,
            (Reservation r) =>
                newReservation = r.copyWith(client: r.client ?? newClient),
          ),
        );
      }

      return Right<ApiException, Tuple2<Reservation, Client?>>(
        Tuple2<Reservation, Client?>(newReservation!, newClient),
      );
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Create reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Tuple2<Reservation, Client?>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Create reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Tuple2<Reservation, Client?>>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Update reservation.
  /// - [reservation] is the reservation to be updated.
  /// - [payViaNearpay] Whether to pay via Nearpay, If true, the reservation will be created but not confirmed.
  ///
  Future<Either<ApiException, Tuple2<Reservation, Client?>>> updateReservation({
    required Reservation reservation,
    List<Service>? newServices,
    List<ServicesPackage>? newServicesPackages,
    List<Service>? removedServices,
    List<ServicesPackage>? removedServicesPackages,
    Client? newClient,
    bool payViaNearpay = false,
    bool clearClient = false,
  }) async {
    try {
      String? newClientId = reservation.client?.id;
      Reservation? newReservation;

      logger.i(
        'Update reservation services:\nNew: $newServices\n'
        'Removed: $removedServices\n'
        'New Packages: $newServicesPackages\n'
        'Removed Packages: $removedServicesPackages',
      );

      // Create new client if it exists & confirm reservation if it's completed.
      if (newClient != null) {
        final Either<ApiException, Client> clientResult = await createClient(
          newClient,
        );
        ApiException? clientError;
        clientResult.fold(
          (ApiException l) => clientError = l,
          (Client r) => newClientId = r.id,
        );
        if (clientError != null) {
          return Left<ApiException, Tuple2<Reservation, Client?>>(clientError!);
        }
      }

      // Step 1: Detach removed services/packages first
      if ((removedServices?.isNotEmpty ?? false) ||
          (removedServicesPackages?.isNotEmpty ?? false)) {
        await detachServicesFromReservation(
          reservationId: reservation.id ?? '',
          servicesIds: removedServices?.ids ?? <String>[],
          servicesPackagesIds: removedServicesPackages?.ids ?? <String>[],
        );
      }

      // Step 2: Attach new services/packages before updating reservation
      if ((newServices?.isNotEmpty ?? false) ||
          (newServicesPackages?.isNotEmpty ?? false)) {
        await addServicesToReservation(
          reservationId: reservation.id ?? '',
          servicesIds: newServices?.ids ?? <String>[],
          servicesPackagesIds: newServicesPackages?.ids ?? <String>[],
        );
      }

      // Step 3: Update reservation details after attach/detach is complete
      await apiBaseHelper
          .post(
            endpoint: '$ordersEndpoint/${reservation.id}',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: <String, dynamic>{
              'reservation_id': reservation.id,
              'user_id': reservation.specialistId,
              // 'created_by_id': reservation.createdBy,
              if (newClientId != null || clearClient)
                'customer_id': newClientId,
              'amount': reservation.totalPrice,
              'payment_method': reservation.paymentMethod.name,
              'start_time': _formatToServerTimezone(reservation.startTime),
              'end_time': _formatToServerTimezone(reservation.finishTime),
              'CardPaymentTotal': reservation.totalPriceCredit,
              'CashPaymentTotal': reservation.totalPriceCash,
            },
          )
          .then(
            (Response<dynamic> value) =>
                newReservation = Reservation.fromResponse(
                  value.data?['data'],
                  parseDateTime: getSalonLocalTimeFromUtc,
                ),
          );

      // Confirm reservation if it's completed and not paying via Nearpay.
      // This happens after all services are added/removed and reservation is updated.
      if (reservation.status.isCompleted && !payViaNearpay) {
        await confirmReservation(reservation.id ?? '').then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) => null,
            (void r) => newReservation = newReservation!.copyWith(
              status: ElementStatus.completed,
            ),
          ),
        );
      }

      await getReservation(reservation.id ?? '').then(
        (Either<ApiException, Reservation> value) => value.fold(
          (ApiException l) =>
              logger.e('Failed to fetch updated reservation: ${l.message}'),
          (Reservation r) {
            newReservation = r.copyWith(
              client: newClient?.copyWith(id: newClientId) ?? r.client,
              services: reservation.services,
              servicesPackage: reservation.servicesPackage,
            );
          },
        ),
      );

      return Right<ApiException, Tuple2<Reservation, Client?>>(
        Tuple2<Reservation, Client?>(
          newReservation!,
          newClient?.copyWith(id: newClientId),
        ),
      );
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Update reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Tuple2<Reservation, Client?>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Update reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Tuple2<Reservation, Client?>>(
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
      final UserSettingsCubit? userSettingsCubit =
          GetIt.I.isRegistered<UserSettingsCubit>()
          ? GetIt.I<UserSettingsCubit>()
          : null;

      final Map<String, int> serviceCounter = Map<String, int>.from(
        userSettingsCubit?.state.userPreferences.serviceCounter ??
            <String, int>{},
      );
      final Map<String, int> servicePackageCounter = Map<String, int>.from(
        userSettingsCubit?.state.userPreferences.servicePackageCounter ??
            <String, int>{},
      );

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
          body: jsonEncode(<String, dynamic>{
            'order': reservationId,
            'serviceIds': servicesIds,
            'packageIds': servicesPackagesIds,
          }),
        ),

        // Update services & packages order count in the cache.
        if (GetIt.I.isRegistered<AppServices>() && userSettingsCubit != null)
          GetIt.I<AppServices>().updateUserPreferences(
            userSettingsCubit.state.userPreferences.copyWith(
              serviceCounter: serviceCounter,
              servicePackageCounter: servicePackageCounter,
            ),
          ),
      ]);

      return const Right<ApiException, void>(null);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Add services to reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Add services to reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: ordersAttach),
      );
    }
  }

  /// Detach services & packages from the reservation.
  /// - [reservationId] is the id of the reservation.
  /// Detach services & packages from the reservation.
  /// - [reservationId] is the id of the reservation.
  /// - [servicesIds] is the list of services ids to be detached from the reservation.
  /// - [servicesPackagesIds] is the list of services packages ids to be detached from the reservation.
  Future<Either<ApiException, void>> detachServicesFromReservation({
    required String reservationId,
    required List<String> servicesIds,
    required List<String> servicesPackagesIds,
  }) async {
    try {
      await apiBaseHelper.post(
        endpoint: ordersDetach,
        body: jsonEncode(<String, dynamic>{
          'order': reservationId,
          'serviceIds': servicesIds,
          'packageIds': servicesPackagesIds,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Detach services from reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Detach services from reservation error',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: ordersDetach),
      );
    }
  }

  /// Cancel reservation.
  /// - [reservationId] is the id of the reservation to be cancelled.
  Future<Either<ApiException, void>> cancelReservation(
    String reservationId,
  ) async {
    try {
      final Response<Map<String, dynamic>> result = await apiBaseHelper.post(
        endpoint: '$ordersCancel/$reservationId',
      );
      return result.isSuccessful
          ? const Right<ApiException, void>(null)
          : Left<ApiException, void>(
              UnknownException(
                message: LocaleKeys.error_happened.tr(),
                url: '$ordersCancel/$reservationId',
              ),
            );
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
          .post(endpoint: '$ordersConfirm/$reservationId')
          .then(
            (Response<dynamic> value) => value.isSuccessful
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

  /// Bind reservation with transaction UUID
  ///
  /// - [reservationId] the ID of the reservation to bind.
  /// - [transactionId] the transaction UUID to bind to the reservation.
  /// - [deviceId] the device ID to bind to the reservation.
  Future<Either<ApiException, void>> bindReservationToTransaction({
    required String reservationId,
    required String transactionId,
    required String deviceId,
  }) async {
    final String endpoint = Endpoints.posOrder;
    try {
      final Response<Map<String, dynamic>> result = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'order_id': reservationId,
          'pos_id': transactionId,
          'device_id': deviceId,
        },
      );
      return result.isSuccessful
          ? const Right<ApiException, void>(null)
          : Left<ApiException, void>(
              UnknownException(
                message: LocaleKeys.error_happened.tr(),
                url: endpoint,
              ),
            );
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Create new client.
  /// - [client] is the client to be created.
  ///
  /// Returns new instance of the client with the id.
  Future<Either<ApiException, Client>> createClient(Client client) async {
    final String endpoint = Endpoints.customers;
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: endpoint,
            body: FormData.fromMap(<String, dynamic>{
              if (client.name.isNotBlank) 'nickname': client.name,
              'mobile_number': client.phoneNumber,
              'mobile_country_code': client.dialCode,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Client>(
          Client.fromAttributesResponse(response['data']),
        );
      }

      return Left<ApiException, Client>(
        UnknownException(message: 'Failed to create client', url: endpoint),
      );
    } on ApiException catch (error, stackTrace) {
      logger.e('Create client error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Client>(error);
    } catch (error, stackTrace) {
      logger.e('Create client error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get all clients.
  Future<Either<ApiException, QueryList<Client>>> getClients({
    String? userId,
    String? name,
    String? phoneNumber,
    QueryList<Client>? oldQueryList,
    int? perPage,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localReservationDataSource.getCachedClients();
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: userId == null
                ? Endpoints.customers
                : '${Endpoints.customers}/$userId',
            queryParameters: <String, dynamic>{
              AppStrings.perPage: perPage ?? kPerPage,
              if (oldQueryList?.isNotLastPage ?? false)
                AppStrings.page: (oldQueryList?.currentPage ?? 0) + 1,
              if (name != null) 'nickname': name,
              if (phoneNumber != null) 'mobile': phoneNumber,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      QueryList<Client> newQueryList =
          oldQueryList ?? const QueryList<Client>(data: <Client>[]);

      if (response['data'] != null) {
        newQueryList = oldQueryList == null
            ? QueryList<Client>.fromResponse(
                response,
                (Map<String, dynamic> p0) => Client.fromAttributesResponse(p0),
              )
            : oldQueryList.nextPage(
                json: response,
                fromJson: (Map<String, dynamic> p0) =>
                    Client.fromAttributesResponse(p0),
              );
      }

      await _localReservationDataSource.cacheClients(newQueryList.data);

      return Right<ApiException, QueryList<Client>>(newQueryList);
    } on ApiException catch (error, stackTrace) {
      logger.e('Get clients error', error: error, stackTrace: stackTrace);

      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, QueryList<Client>> cachedData =
            await _localReservationDataSource.getCachedClients();
        return cachedData.fold(
          (ApiException _) => Left<ApiException, QueryList<Client>>(error),
          (QueryList<Client> cached) =>
              Right<ApiException, QueryList<Client>>(cached),
        );
      }

      return Left<ApiException, QueryList<Client>>(error);
    } catch (error, stackTrace) {
      logger.e('Get clients error', error: error, stackTrace: stackTrace);
      return Left<ApiException, QueryList<Client>>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Get clint name by phone number.
  /// - [phoneNumber] is the phone number of the client.
  Future<Either<ApiException, Client>> getClient(String phoneNumber) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        return await _localReservationDataSource.getCachedClient(phoneNumber);
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: Endpoints.customers,
            queryParameters: <String, dynamic>{'phone_number': phoneNumber},
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Client>(Client.fromResponse(response));
      } else {
        return Left<ApiException, Client>(
          NotFoundException(message: 'Client not found', url: ordersEndpoint),
        );
      }
    } on ApiException catch (error) {
      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, Client> cachedData =
            await _localReservationDataSource.getCachedClient(phoneNumber);
        return cachedData.fold(
          (ApiException _) => Left<ApiException, Client>(error),
          (Client cached) => Right<ApiException, Client>(cached),
        );
      }

      return Left<ApiException, Client>(error);
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: ordersEndpoint),
      );
    }
  }

  /// Download invoice PDF
  Future<Either<ApiException, List<int>>> downloadInvoice(
    String reservationId,
  ) async {
    final String endpoint = Endpoints.invoice(reservationId);
    try {
      final Response<List<int>> response = await apiBaseHelper.dio
          .get<List<int>>(
            endpoint,
            options: Options(responseType: ResponseType.bytes),
          );
      if (response.data == null || response.data!.isEmpty) {
        return Left<ApiException, List<int>>(
          UnknownException(
            message: 'No data received from server',
            url: endpoint,
          ),
        );
      }

      return Right<ApiException, List<int>>(response.data!);
    } on ApiException catch (error) {
      return Left<ApiException, List<int>>(error);
    } catch (error) {
      return Left<ApiException, List<int>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }
}
