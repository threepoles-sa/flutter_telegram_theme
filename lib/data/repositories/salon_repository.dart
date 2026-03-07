import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/data_sources/local_salon_data_source.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/models/location/salon_city.dart';
import 'package:salon_template/data/models/location/salon_neighborhood.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_management_repository.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/membership_record.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/stage_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/utilities/date_time_utils.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:world_countries/world_countries.dart';

@injectable
class SalonRepository extends AbstractRepository {
  final String salonsEndpoint = Endpoints.salons;
  final LocalSalonDataSource _localSalonDataSource = LocalSalonDataSource();
  ITimezoneService get _timezoneService => GetIt.I<ITimezoneService>();

  SalonRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  bool _parseIsActive(dynamic v) {
    if (v == null) {
      return false;
    }
    if (v is bool) {
      return v;
    }
    if (v is int) {
      return v == 1;
    }
    if (v is String) {
      final String s = v.trim().toLowerCase();
      return s == '1' || s == 'true' || s == 'yes';
    }
    return false;
  }

  /// Get the salon's country code for timezone conversions.
  /// Returns null if salon or countryCode is not available.
  String? _getSalonCountryCode() {
    try {
      if (GetIt.I.isRegistered<AppServices>()) {
        return GetIt.I<AppServices>().salon?.countryCode;
      }
    } catch (_) {}
    return null;
  }

  /// Verify the registration OTP.
  ///
  /// params:
  /// - [otp] is the OTP code to be verified. (required)
  /// - [dialCode] is the dial code of the phone number.
  /// - [phoneNumber] is the phone number of the user. (required)
  /// - [password] is the password of the user. (required)
  /// - [name] name of the salon. (required)
  /// - [placeGeometry] is the location of the salon. (optional)
  /// - [salonLogo] is the logo of the salon. (optional)
  /// - [commercialRegister] is the commercial register of the salon. (optional)
  ///
  /// returns:
  /// Token if the registration is successful, otherwise an [ApiException].
  Future<Either<ApiException, User>> verifyRegister({
    required String otp,
    required String objectId,
    required Map<String, dynamic> registrationBody,
  }) async {
    try {
      final Map<String, dynamic> newBody = _cloneMultipartFiles(
        registrationBody,
      );

      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: Endpoints.verifyRegistrationOtp,
        body: FormData.fromMap(<String, dynamic>{
          'code': otp,
          'object_id': objectId,
          ...newBody,
        }),
      );

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};

      if (data['data'] != null) {
        return Right<ApiException, User>(
          User(
            id: data['data']['id'] ?? '',
            name: '',
            token: data['data']['attributes']['jwt'] ?? '',
          ),
        );
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: Endpoints.verifyRegistrationOtp,
          ),
        );
      }
    } on ApiException catch (error) {
      logger.e('ApiException: $error');
      return Left<ApiException, User>(error);
    } catch (error) {
      logger.e('UnknownException: $error');
      return Left<ApiException, User>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.verifyRegistrationOtp,
        ),
      );
    }
  }

  Map<String, dynamic> _cloneMultipartFiles(Map<String, dynamic> input) {
    final Map<String, dynamic> result = <String, dynamic>{};

    dynamic cloneValue(value) {
      if (value == null) {
        return null;
      }

      try {
        if (value is MultipartFile) {
          return value.clone();
        }
      } catch (_) {}

      if (value is Map<String, dynamic>) {
        return _cloneMultipartFiles(value);
      }

      if (value is List) {
        return value.map(cloneValue).toList();
      }

      return value;
    }

    input.forEach((String key, value) {
      result[key] = cloneValue(value);
    });

    return result;
  }

  /// Send registration OTP.
  ///
  /// Parameters:
  ///
  /// - [dialCode] is the dial code of the phone number.
  /// - [phoneNumber] is the phone number to send the OTP to.
  Future<Either<ApiException, Map<String, dynamic>>> sendRegistrationOtp({
    required String dialCode,
    required String phoneNumber,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: Endpoints.sendRegistrationOtp,
            body: <String, dynamic>{
              'mobile_country_code': dialCode,
              'mobile_number': phoneNumber,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // if (response['data'] != null) {
      //   return Right<ApiException, String>(response['data']['otp']);
      // } else {
      //   return Left<ApiException, String>(
      //     UnknownException(
      //       message: response['message'],
      //       url: Endpoints.sendRegistrationOtp,
      //     ),
      //   );
      // }
      return Right<ApiException, Map<String, dynamic>>(response);
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.sendRegistrationOtp,
        ),
      );
    }
  }

  /// Get salon data.
  /// - [salonId] is the id of the salon to be fetched.
  ///
  /// Returns the salon data.
  Future<Either<ApiException, Salon>> getSalon(int salonId) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: '$salonsEndpoint/$salonId')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        // Support both JSON:API (data+relationships) and legacy map shapes.
        try {
          return Right<ApiException, Salon>(Salon.fromResponse(response));
        } catch (_) {
          return Right<ApiException, Salon>(
            Salon.fromMap(Map<String, dynamic>.from(response['data'])),
          );
        }
      } else {
        return Left<ApiException, Salon>(
          UnknownException(
            message: response['message'],
            url: '$salonsEndpoint/$salonId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error) {
      return Left<ApiException, Salon>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/$salonId',
        ),
      );
    }
  }

  /// Create a new branch (Salon).
  ///
  /// If [organizationId] is provided, the request is sent to
  /// `/organizations/{id}/salons` (organization-scoped branches).
  /// Otherwise it falls back to `/salons`.
  Future<Either<ApiException, Salon>> createBranch({
    required String name,
    required String organizationId,
    PlaceGeometry? placeGeometry,
    MultipartFile? salonLogo,
    MultipartFile? commercialRegister,
    String? countryCode,
  }) async {
    final String endpoint = salonsEndpoint;

    try {
      // Determine currency using provided countryCode or fall back to salon's country
      final String? effectiveCountryCode =
          countryCode ?? _getSalonCountryCode();
      Currency? currency;
      if (effectiveCountryCode != null && effectiveCountryCode.isNotEmpty) {
        try {
          final WorldCountry fiatCountry = WorldCountry.fromCodeShort(
            effectiveCountryCode,
          );
          if (fiatCountry.currencies != null &&
              fiatCountry.currencies!.isNotEmpty) {
            currency = fiatCountry.currencies!.first;
          }
        } catch (_) {}
      }

      final Map<String, dynamic> body = _cloneMultipartFiles(<String, dynamic>{
        'name': name,
        'organization_id': organizationId,
        if (countryCode != null && countryCode.isNotEmpty)
          'country_code': countryCode,
        if (placeGeometry != null) 'location': placeGeometry.toJson(),
        if (salonLogo != null) 'image': salonLogo,
        if (commercialRegister != null)
          'commercial_register': commercialRegister,
        // Include currency (fallback to SAR)
        'currency': currency?.code ?? 'SAR',
      });

      final Map<String, dynamic> response = await apiBaseHelper
          .post(endpoint: endpoint, body: FormData.fromMap(body))
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        try {
          return Right<ApiException, Salon>(Salon.fromResponse(response));
        } catch (_) {
          return Right<ApiException, Salon>(
            Salon.fromMap(Map<String, dynamic>.from(response['data'])),
          );
        }
      }

      return Left<ApiException, Salon>(
        UnknownException(
          message:
              response['message']?.toString() ?? LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error) {
      return Left<ApiException, Salon>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Update a branch (Salon).
  ///
  /// This is an alias for [updateSalon] to keep naming aligned with
  /// the "branch" terminology.
  Future<Either<ApiException, Salon>> updateBranch({
    required String branchId,
    String? name,
    PlaceGeometry? placeGeometry,
    MultipartFile? salonLogo,
    MultipartFile? commercialRegister,
  }) => updateSalon(
    salonId: branchId,
    name: name,
    placeGeometry: placeGeometry,
    salonLogo: salonLogo,
    commercialRegister: commercialRegister,
  );

  /// Get organizations list including their salons/branches.
  ///
  /// - [name] is an optional query parameter to filter organizations by name.
  /// - [retrieveWithSubscriptions] if true, includes subscription data for each salon.
  ///
  /// This calls the `/users/salons` endpoint, which returns a top-level
  /// `organizations` array of objects shaped like
  /// `{ "organization": {...}, "salons": [ ... ] }`.
  /// The method parses the response into a `List<Organization>` and returns an
  /// empty list when none are present.
  Future<Either<ApiException, List<Organization>>> getOrganizations({
    String? name,
    bool retrieveWithSubscriptions = false,
  }) async {
    final String orgEndpoint = '${Endpoints.users}/salons';

    try {
      final Map<String, dynamic> orgResponse = await apiBaseHelper
          .get(
            endpoint: orgEndpoint,
            queryParameters: name.isNotBlank
                ? <String, dynamic>{'salon_name': name}
                : null,
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (orgResponse['organizations'] is List) {
        List<Organization> organizations = <Organization>[];

        for (final dynamic rawItem in orgResponse['organizations'] as List) {
          try {
            if (rawItem is Map) {
              // The API shape contains an 'organization' object and a 'salons' list
              final Map<String, dynamic> item = Map<String, dynamic>.from(
                rawItem,
              );
              final Map<String, dynamic>? orgAttrs = item['organization'] is Map
                  ? Map<String, dynamic>.from(item['organization'])
                  : null;

              final List<Salon> salons = <Salon>[];
              if (item['salons'] is List) {
                for (final dynamic s in item['salons'] as List) {
                  try {
                    if (s is Map) {
                      salons.add(
                        Salon.fromResponse(Map<String, dynamic>.from(s)),
                      );
                    }
                  } catch (error, stackTrace) {
                    logger.e(
                      'Failed to parse salon in organization',
                      error: error,
                      stackTrace: stackTrace,
                    );
                  }
                }
              }

              final String? id = orgAttrs?['id']?.toString();
              final String name = orgAttrs?['name']?.toString() ?? '';
              final OrganizationStatus status = OrganizationStatus.fromString(
                orgAttrs?['status']?.toString(),
              );

              organizations.add(
                Organization(
                  id: id,
                  name: name,
                  status: status,
                  salons: salons,
                ),
              );
            }
          } catch (_) {
            // ignore and continue
          }
        }

        if (retrieveWithSubscriptions) {
          final SubscriptionManagementRepository
          subscriptionManagementRepository = SubscriptionManagementRepository(
            apiBaseHelper: apiBaseHelper,
            salonId: salonId,
            userId: userId,
          );

          // fire requests in parallel for all orgs
          final List<Future<Organization>> futures = organizations.map((
            Organization org,
          ) async {
            try {
              final Either<ApiException, SubscriptionHistory> histRes =
                  await subscriptionManagementRepository.getSubscriptionHistory(
                    page: 1,
                    perPage: 1,
                    salonId: org.salons.isNotEmpty ? org.salons.first.id : null,
                  );
              return histRes.fold(
                (ApiException error) {
                  logger.e(
                    'Failed to fetch subscription for salon',
                    error: error,
                  );
                  return org;
                },
                (SubscriptionHistory subscriptionHistory) {
                  if (subscriptionHistory.items.isNotEmpty) {
                    final SubscriptionRecord record = subscriptionHistory
                        .items
                        .first
                        .toRecord();
                    return org.copyWith(
                      subscription: record,
                      salons: org.salons
                          .map((Salon s) => s.copyWith(subscription: record))
                          .toList(),
                    );
                  }
                  return org;
                },
              );
            } catch (error, stackTrace) {
              logger.e(
                'Error fetching subscription for salon',
                error: error,
                stackTrace: stackTrace,
              );
              return org;
            }
          }).toList();

          // await all updates
          organizations = await Future.wait(futures);
        }

        return Right<ApiException, List<Organization>>(organizations);
      }

      // No organizations in response -> return empty list
      return const Right<ApiException, List<Organization>>(<Organization>[]);
    } on ApiException catch (error) {
      return Left<ApiException, List<Organization>>(error);
    } catch (error) {
      return Left<ApiException, List<Organization>>(
        UnknownException(message: error.toString(), url: orgEndpoint),
      );
    }
  }

  Future<Either<ApiException, Organization>> createOrganization({
    required String name,
    required String countryCode,
    required String currencyCode,
    MultipartFile? image,
  }) async {
    const String endpoint = Endpoints.organizations;
    try {
      final Map<String, dynamic> body = _cloneMultipartFiles(<String, dynamic>{
        'name': name,
        if (image != null) 'image': image,
        'country_code': countryCode,
        'currency': currencyCode,
      });

      final Map<String, dynamic> response = await apiBaseHelper
          .post(endpoint: endpoint, body: FormData.fromMap(body))
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        try {
          final Map<String, dynamic> data = response['data'] is Map
              ? Map<String, dynamic>.from(response['data'])
              : <String, dynamic>{};
          final Map<String, dynamic> attrs = data['attributes'] is Map
              ? Map<String, dynamic>.from(data['attributes'])
              : data;

          final String? id = data['id']?.toString() ?? attrs['id']?.toString();
          final String orgName = attrs['name']?.toString() ?? name;
          final OrganizationStatus status = OrganizationStatus.fromString(
            attrs['status']?.toString(),
          );

          return Right<ApiException, Organization>(
            Organization(
              id: id,
              name: orgName,
              status: status,
              salons: <Salon>[],
            ),
          );
        } catch (_) {
          return Right<ApiException, Organization>(
            Organization(
              id: response['data']['id']?.toString(),
              name: response['data']['name']?.toString() ?? name,
              status: OrganizationStatus.fromString(
                response['data']['status']?.toString(),
              ),
              salons: <Salon>[],
            ),
          );
        }
      }

      return Left<ApiException, Organization>(
        UnknownException(
          message:
              response['message']?.toString() ?? LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, Organization>(error);
    } catch (error) {
      return Left<ApiException, Organization>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Update salon data.
  /// - [salonId] is the id of the salon to be updated.
  /// - [name] is the name of the salon to be updated.
  /// - [placeGeometry] is the location of the salon to be updated.
  /// - [salonLogo] is the logo of the salon to be updated.
  /// - [commercialRegister] is the commercial register of the salon to be updated.
  ///
  Future<Either<ApiException, Salon>> updateSalon({
    required String salonId,
    String? name,
    PlaceGeometry? placeGeometry,
    MultipartFile? salonLogo,
    MultipartFile? commercialRegister,
  }) async {
    logger.i('Updating salon with id: ${salonLogo == null}');
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: '$salonsEndpoint/$salonId',
            queryParameters: <String, dynamic>{'_method': 'PATCH'},
            body: FormData.fromMap(<String, dynamic>{
              if (name != null) 'name': name,

              // Salon location parameters
              if (placeGeometry != null)
                'location':
                    '${placeGeometry.latitude},${placeGeometry.longitude},${placeGeometry.geohash},${placeGeometry.countryCode},${placeGeometry.cityCode},${placeGeometry.addressAr}',

              // Files
              if (salonLogo != null) 'image': salonLogo,

              if (commercialRegister != null)
                'commercial_register': commercialRegister,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Salon>(Salon.fromResponse(response));
      } else {
        return Left<ApiException, Salon>(
          UnknownException(
            message: response['message'],
            url: '$salonsEndpoint/$salonId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error) {
      return Left<ApiException, Salon>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/$salonId',
        ),
      );
    }
  }

  Future<Either<ApiException, void>> approveSalonRequest({
    required String salonId,
  }) async {
    try {
      await apiBaseHelper.post(
        endpoint: Endpoints.approveSalonRequest(salonId),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.approveSalonRequest(salonId),
        ),
      );
    }
  }

  /// Fetch the list of available cities, optionally filtered by [countryCode].
  Future<Either<ApiException, QueryList<SalonCity>>> getCities({
    String? countryCode,
    String? query,
    QueryList<SalonCity>? oldQueryList,
  }) async {
    QueryList<SalonCity> newQueryList =
        oldQueryList ?? const QueryList<SalonCity>(data: <SalonCity>[]);

    final String normalizedQuery = query?.trim().toLowerCase() ?? '';

    if (countryCode == 'DUMMY') {
      await Future.delayed(const Duration(milliseconds: 450));

      final List<SalonCity> dummyCities = <SalonCity>[
        const SalonCity(id: '1', name: 'Riyadh', nameAr: 'الرياض'),
        const SalonCity(id: '2', name: 'Jeddah', nameAr: 'جدة'),
        const SalonCity(id: '3', name: 'Dammam', nameAr: 'الدمام'),
        const SalonCity(id: '4', name: 'Makkah', nameAr: 'مكة'),
        const SalonCity(id: '5', name: 'Madinah', nameAr: 'المدينة'),
        const SalonCity(id: '6', name: 'Khobar', nameAr: 'الخبر'),
        const SalonCity(id: '7', name: 'Abha', nameAr: 'أبها'),
        const SalonCity(id: '8', name: 'Taif', nameAr: 'الطائف'),
      ];

      final List<SalonCity> filteredCities = normalizedQuery.isEmpty
          ? dummyCities
          : dummyCities.where((SalonCity city) => city.name.toLowerCase().contains(normalizedQuery) ||
                  (city.nameAr?.contains(query?.trim() ?? '') ?? false)).toList();

      final int currentPage = (oldQueryList?.currentPage ?? 0) + 1;
      final int totalPages = filteredCities.isEmpty
          ? 0
          : (filteredCities.length / kPerPage).ceil();
      final int startIndex = (currentPage - 1) * kPerPage;
      final int endIndex = startIndex + kPerPage > filteredCities.length
          ? filteredCities.length
          : startIndex + kPerPage;

      if (startIndex >= filteredCities.length) {
        return Right<ApiException, QueryList<SalonCity>>(newQueryList);
      }

      newQueryList = QueryList<SalonCity>(
        data: <SalonCity>[
          ...newQueryList.data,
          ...filteredCities.sublist(startIndex, endIndex),
        ],
        currentPage: currentPage,
        lastPage: totalPages,
      );

      return Right<ApiException, QueryList<SalonCity>>(newQueryList);
    }

    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: Endpoints.cities,
            queryParameters: <String, dynamic>{
              if (countryCode != null) 'country_code': countryCode,
              if (query?.trim().isNotEmpty ?? false) 'query': query?.trim(),
              'page': (oldQueryList?.currentPage ?? 0) + 1,
              'per_page': kPerPage,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        newQueryList = oldQueryList == null
            ? QueryList<SalonCity>.fromResponse(
                response,
                (Map<String, dynamic> json) => SalonCity.fromJson(json),
              )
            : oldQueryList.nextPage(
                json: response,
                fromJson: (Map<String, dynamic> json) =>
                    SalonCity.fromJson(json),
              );
      }

      return Right<ApiException, QueryList<SalonCity>>(newQueryList);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<SalonCity>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<SalonCity>>(
        UnknownException(message: error.toString(), url: Endpoints.cities),
      );
    }
  }

  /// Fetch the list of neighborhoods that belong to [cityId].
  Future<Either<ApiException, QueryList<SalonNeighborhood>>> getNeighborhoods(
    String cityId, {
    String? query,
    QueryList<SalonNeighborhood>? oldQueryList,
  }) async {
    QueryList<SalonNeighborhood> newQueryList =
        oldQueryList ??
        const QueryList<SalonNeighborhood>(data: <SalonNeighborhood>[]);

    final String normalizedQuery = query?.trim().toLowerCase() ?? '';

    if (cityId == 'DUMMY') {
      await Future.delayed(const Duration(milliseconds: 450));

      final List<SalonNeighborhood> dummyNeighborhoods = <SalonNeighborhood>[
        const SalonNeighborhood(
          id: '11',
          cityId: '1',
          name: 'Olaya',
          nameAr: 'العليا',
        ),
        const SalonNeighborhood(
          id: '12',
          cityId: '1',
          name: 'Salahuddin',
          nameAr: 'صلاح الدين',
        ),
        const SalonNeighborhood(
          id: '13',
          cityId: '1',
          name: 'Al Salam',
          nameAr: 'السلام',
        ),
        const SalonNeighborhood(
          id: '21',
          cityId: '2',
          name: 'Al Rawdah',
          nameAr: 'الروضة',
        ),
        const SalonNeighborhood(
          id: '22',
          cityId: '2',
          name: 'Al Zahraa',
          nameAr: 'الزهراء',
        ),
        const SalonNeighborhood(
          id: '31',
          cityId: '3',
          name: 'Al Faisaliyah',
          nameAr: 'الفيصلية',
        ),
      ].where((SalonNeighborhood item) => item.cityId == cityId).toList();

      final List<SalonNeighborhood> filteredNeighborhoods =
          normalizedQuery.isEmpty
          ? dummyNeighborhoods
          : dummyNeighborhoods.where((SalonNeighborhood neighborhood) {
              return neighborhood.name.toLowerCase().contains(
                    normalizedQuery,
                  ) ||
                  (neighborhood.nameAr?.contains(query?.trim() ?? '') ?? false);
            }).toList();

      final int currentPage = (oldQueryList?.currentPage ?? 0) + 1;
      final int totalPages = filteredNeighborhoods.isEmpty
          ? 0
          : (filteredNeighborhoods.length / kPerPage).ceil();
      final int startIndex = (currentPage - 1) * kPerPage;
      final int endIndex = startIndex + kPerPage > filteredNeighborhoods.length
          ? filteredNeighborhoods.length
          : startIndex + kPerPage;

      if (startIndex >= filteredNeighborhoods.length) {
        return Right<ApiException, QueryList<SalonNeighborhood>>(newQueryList);
      }

      newQueryList = QueryList<SalonNeighborhood>(
        data: <SalonNeighborhood>[
          ...newQueryList.data,
          ...filteredNeighborhoods.sublist(startIndex, endIndex),
        ],
        currentPage: currentPage,
        lastPage: totalPages,
      );

      return Right<ApiException, QueryList<SalonNeighborhood>>(newQueryList);
    }

    final String endpoint = Endpoints.neighborhoodsByCity(cityId);
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: endpoint,
            queryParameters: <String, dynamic>{
              if (query?.trim().isNotEmpty ?? false) 'query': query?.trim(),
              'page': (oldQueryList?.currentPage ?? 0) + 1,
              'per_page': kPerPage,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        newQueryList = oldQueryList == null
            ? QueryList<SalonNeighborhood>.fromResponse(
                response,
                (Map<String, dynamic> json) => SalonNeighborhood.fromJson(json),
              )
            : oldQueryList.nextPage(
                json: response,
                fromJson: (Map<String, dynamic> json) =>
                    SalonNeighborhood.fromJson(json),
              );
      }

      return Right<ApiException, QueryList<SalonNeighborhood>>(newQueryList);
    } on ApiException catch (error) {
      return Left<ApiException, QueryList<SalonNeighborhood>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<SalonNeighborhood>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Check is the salon data exist.
  /// - [phoneNumber] is the phone number of the salon to be checked.
  ///
  /// if the salon exist return the id of the salon.
  Future<Either<ApiException, int>> isSalonExist(String phoneNumber) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: '$salonsEndpoint/phone_number/$phoneNumber')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id']);
      } else {
        return Left<ApiException, int>(
          UnknownException(
            message: response['message'],
            url: '$salonsEndpoint/phone_number/$phoneNumber',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/phone_number/$phoneNumber',
        ),
      );
    }
  }

  /// Get [StageSettings] data.
  Future<Either<ApiException, StageSettings>> getStageSettings() async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: Endpoints.stageSettings)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, StageSettings>(
          StageSettings.fromJson(response),
        );
      } else {
        return Left<ApiException, StageSettings>(
          UnknownException(
            message: response['message'],
            url: Endpoints.stageSettings,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, StageSettings>(error);
    } catch (error) {
      return Left<ApiException, StageSettings>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.stageSettings,
        ),
      );
    }
  }

  /// Update salon availability.
  Future<Either<ApiException, void>> updateSalonAvailability(
    bool isAvailable,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: '$salonsEndpoint/$salonId',
        body: <String, dynamic>{'is_available': isAvailable},
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/$salonId',
        ),
      );
    }
  }

  /// Update opening hours.
  /// - [weekDays] is the list of [WeekDay] to be updated.
  ///
  Future<Either<ApiException, void>> updateWorkingHours(
    List<WeekDay> weekDays, {
    bool forceUpdate = false,
  }) async {
    try {
      // Build form-style fields expected by the backend like:
      // shifts[0][id]: 1
      // shifts[0][name]: Morning Shift Updated
      // shifts[0][name_of_day]: Saturday
      // shifts[0][start_time]: 2025-12-20 10:00:00
      // shifts[0][end_time]: 2025-12-20 18:00:00
      // shifts[0][is_active]: 1
      final Map<String, dynamic> formBody = <String, dynamic>{
        'force_update': forceUpdate ? 1 : 0,
      };
      int shiftIndex = 0;
      for (final WeekDay day in weekDays) {
        for (final Period period in day.periods) {
          final String dayName = _dayNameFromDateTime(period.from);
          logger.i(
            'Updating working hours: periodId=${period.id}, day=${dayName}, '
            'from=${period.from}, to=${period.to}, isOpen=${day.isOpen}',
          );

          final String prefix = 'shifts[$shiftIndex]';
          // prefer explicit period id when present
          if (period.id != null) {
            formBody['$prefix[id]'] = period.id;
          }

          // Use salon-aware formatter to ensure timezone correctness
          formBody['$prefix[start_time]'] = _formatToServerTimezone(
            period.from,
          );
          formBody['$prefix[end_time]'] = _formatToServerTimezone(period.to);
          formBody['$prefix[is_active]'] = day.isOpen ? 1 : 0;
          shiftIndex++;
        }
      }

      await apiBaseHelper.post(
        endpoint: Endpoints.shifts,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(formBody),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: Endpoints.shifts),
      );
    }
  }

  /// Create new working hours entries.
  /// Returns a list of created periods with their IDs assigned by the server.
  Future<Either<ApiException, List<Period>>> createWorkingHours(
    List<WeekDay> workingHours,
  ) async {
    try {
      // Build form-style fields for creating working hours
      // Example:
      // shifts[0][type]: salon_shift
      // shifts[0][name_of_day]: Saturday
      // shifts[0][start_time]: 2025-12-20 09:00:00
      // shifts[0][end_time]: 2025-12-20 17:00:00
      // shifts[0][is_active]: 1
      final Map<String, dynamic> formBody = <String, dynamic>{};
      // include user_id as before
      final String? userId = workingHours
          .expand((WeekDay day) => day.periods)
          .first
          .userId;
      if (userId != null) {
        formBody['user_id'] = userId;
      }

      // Keep track of the original periods in order for mapping
      final List<Period> originalPeriods = workingHours
          .expand((WeekDay day) => day.periods)
          .toList();

      int shiftIndex = 0;
      for (final WeekDay day in workingHours) {
        for (final Period period in day.periods) {
          final String dayName = _dayNameFromDateTime(period.from);

          final String prefix = 'shifts[$shiftIndex]';
          formBody['$prefix[type]'] = 'salon_shift';
          // optional shift name commented out by request
          // formBody['$prefix[name]'] = 'Morning Shift';
          formBody['$prefix[name_of_day]'] = dayName;
          formBody['$prefix[start_time]'] = _formatToServerTimezone(
            period.from,
          );
          formBody['$prefix[end_time]'] = _formatToServerTimezone(period.to);
          formBody['$prefix[is_active]'] = day.isOpen ? 1 : 0;
          shiftIndex++;
        }
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .post(endpoint: Endpoints.shifts, body: FormData.fromMap(formBody))
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // Parse the created shifts from the response
      final List<Period> createdPeriods = <Period>[];
      try {
        final dynamic data = response['data'];
        if (data is List) {
          for (int i = 0; i < data.length && i < originalPeriods.length; i++) {
            final dynamic shift = data[i];
            if (shift is Map && shift['id'] != null) {
              // Create a period with the real ID from the server
              createdPeriods.add(
                originalPeriods[i].copyWith(id: shift['id'].toString()),
              );
            }
          }
        }
      } catch (e) {
        logger.w('Failed to parse createWorkingHours response: $e');
      }

      return Right<ApiException, List<Period>>(createdPeriods);
    } on ApiException catch (error) {
      return Left<ApiException, List<Period>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while creating working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<Period>>(
        UnknownException(message: error.toString(), url: Endpoints.shifts),
      );
    }
  }

  /// Delete working hours by IDs.
  ///
  /// - [ids] is the list of working hours IDs to be deleted.
  Future<Either<ApiException, void>> deleteWorkingHours(
    List<String> ids,
  ) async {
    try {
      await apiBaseHelper.post(
        endpoint: Endpoints.shifts,
        queryParameters: <String, String>{'_method': 'DELETE'},
        body: jsonEncode(<String, dynamic>{'ids': ids}),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: Endpoints.shifts),
      );
    }
  }

  /// Return a salon shift to the specialist's working hours.
  ///
  /// Parameters:
  /// - [userId] is the ID of the specialist.
  /// - [ids] is the list of working hours IDs to be excluded.
  ///
  Future<Either<ApiException, void>> returnSalonShift(
    String userId,
    List<String> ids,
  ) async {
    final String endpoint = '${Endpoints.shifts}/users/override';
    try {
      if (ids.isEmpty) {
        return const Right<ApiException, void>(null);
      }

      // Some backends accept bulk deletes, but if this endpoint only accepts a single id
      // per request we send one request per id in parallel.
      final List<Future<Response<dynamic>>> calls = ids
          .map(
            (String id) => apiBaseHelper.post(
              endpoint: endpoint,
              queryParameters: <String, String>{'_method': 'DELETE'},
              body: FormData.fromMap(<String, dynamic>{
                'user_id': userId,
                'excluded_shift_id': id,
              }),
            ),
          )
          .toList();

      await Future.wait(calls);
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting specialist working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Replace salon shift with a custom time for a specialist.
  ///
  /// Example body:
  /// {
  ///   "force_update": false,
  ///   "items": [
  ///     {
  ///       "user_id": 1,
  ///       "name_of_day": "monday",
  ///       "custom_shifts": [
  ///         {
  ///           "start_time": "2025-01-06 09:00:00",
  ///           "end_time": "2025-01-06 12:00:00"
  ///         }
  ///       ]
  ///     },
  ///     {
  ///       "user_id": 2,
  ///       "name_of_day": "tuesday",
  ///       "custom_shifts": [
  ///         {
  ///           "start_time": "2025-01-07 10:00:00",
  ///           "end_time": "2025-01-07 15:00:00"
  ///         }
  ///       ]
  ///     }
  ///   ]
  /// }
  Future<Either<ApiException, Map<String, dynamic>>>
  replaceSpecialistWorkingHours({
    required List<WeekDay> specialistWeekDays,
    bool forceUpdate = false,
  }) async {
    final String endpoint = '/users/shifts/replace';

    try {
      // Build JSON body matching the new "items" structure:
      // {
      //   "force_update": false,
      //   "items": [
      //     {
      //       "user_id": 1,
      //       "name_of_day": "monday",
      //       "custom_shifts": [ { "start_time": "...", "end_time": "..." } ]
      //     }
      //   ]
      // }
      final Map<String, dynamic> body = <String, dynamic>{
        'force_update': forceUpdate,
        'items': <Map<String, dynamic>>[],
      };

      // Build items per user/day and include day status for every day.
      final Map<String, Map<String, dynamic>> itemsByKey =
          <String, Map<String, dynamic>>{};

      for (final WeekDay day in specialistWeekDays) {
        final String? periodUserId = day.userId;
        if (periodUserId == null) continue;

        final String dayName = day.name.toString().toLowerCase();
        final String key = '$periodUserId|$dayName';

        final Map<String, dynamic> item = itemsByKey.putIfAbsent(
          key,
          () => <String, dynamic>{
            'user_id': periodUserId,
            'name_of_day': dayName,
            'remove_day': day.periods.isEmpty,
            'custom_shifts': <Map<String, dynamic>>[],
          },
        );

        for (final Period p in day.periods) {
          final Map<String, dynamic> shift = <String, dynamic>{
            'start_time': _formatToServerTimezone(p.from),
            'end_time': _formatToServerTimezone(p.to),
            'is_active': day.isOpen,
          };

          (item['custom_shifts'] as List).add(shift);
        }
      }

      body['items'] = itemsByKey.values.toList();

      final Map<String, dynamic> response = await apiBaseHelper
          .post(endpoint: endpoint, body: jsonEncode(body))
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      final Map<String, dynamic> data = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'])
          : <String, dynamic>{};

      return Right<ApiException, Map<String, dynamic>>(data);
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while replacing specialist working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Toggle shift active status.
  ///
  /// - [shiftIds] is the list of shift IDs to be toggled.
  /// - [isActive] is the new active status.
  Future<Either<ApiException, void>> toggleShiftsActiveStatus(
    List<String> shiftIds,
    bool isActive, {
    bool forceUpdate = false,
  }) async {
    final String endpoint = Endpoints.shifts;
    try {
      // Build form-style fields expected by the backend like:
      // shifts[0][id]: 1
      // shifts[0][is_active]: 1
      final Map<String, dynamic> formBody = <String, dynamic>{
        'force_update': forceUpdate ? 1 : 0,
      };
      int shiftIndex = 0;
      for (final String shiftId in shiftIds) {
        final String prefix = 'shifts[$shiftIndex]';
        formBody['$prefix[id]'] = shiftId;
        formBody['$prefix[is_active]'] = isActive ? 1 : 0;
        shiftIndex++;
      }

      await apiBaseHelper.post(
        endpoint: endpoint,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(formBody),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while toggling shifts active status',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get salon's default working hours.
  ///
  /// Returns the salon's working hours as a list of WeekDay.
  /// Uses the /shifts/ endpoint which returns only salon shifts.
  Future<Either<ApiException, List<WeekDay>>> getSalonWorkingHours() async {
    final String endpoint = Endpoints.shifts;
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localSalonDataSource.getCachedWorkingHours();
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: endpoint)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // Get salon's country code for timezone conversions
      final String? countryCode = _getSalonCountryCode();

      if (response['data'] != null) {
        final dynamic data = response['data'];

        if (data is List) {
          // Parse the attributes-based format
          final Map<String, List<Period>> periodsByDay =
              <String, List<Period>>{};
          final Map<String, bool> isOpenByDay = <String, bool>{};

          final Map<String, List<bool>> activeFlagsByDay =
              <String, List<bool>>{};

          int totalEntries = 0;
          int skippedNoDayName = 0;
          int skippedNoPeriod = 0;
          int skippedMalformed = 0;
          int successfullyParsed = 0;

          for (final dynamic entry in data) {
            totalEntries++;
            try {
              final Map<dynamic, dynamic> entryMap =
                  entry as Map<dynamic, dynamic>;
              final Map<String, dynamic> attributes =
                  entryMap['attributes'] as Map<String, dynamic>? ??
                  <String, dynamic>{};

              final String? periodId = entryMap['id']?.toString();
              final String dayNameFromApi =
                  (attributes['name_of_day'] ?? attributes['day_name'] ?? '')
                      .toString();

              final String start = attributes['start_time']?.toString() ?? '';
              final String end = attributes['end_time']?.toString() ?? '';

              // Convert to salon timezone, then determine the day by the salon local date
              // (not by the backend-provided day name).
              final String? dayName = _inferDayNameFromStart(
                start,
                fallbackDayName: dayNameFromApi,
                countryCode: countryCode,
              );
              if (dayName == null || dayName.isEmpty) {
                skippedNoDayName++;
                logger.w(
                  'Skipped salon shift entry: could not determine day name',
                  error:
                      'periodId=$periodId, dayNameFromApi=$dayNameFromApi, start=$start',
                );
                continue;
              }

              if (start.isNotEmpty && end.isNotEmpty) {
                final Period? period = _parsePeriodWithId(
                  start: start,
                  end: end,
                  periodId: periodId,
                  userId: null,
                  type: attributes['type']?.toString(),
                  countryCode: countryCode,
                );
                if (period != null) {
                  periodsByDay
                      .putIfAbsent(dayName, () => <Period>[])
                      .add(period);
                  successfullyParsed++;
                } else {
                  skippedNoPeriod++;
                  logger.w(
                    'Skipped salon shift entry: failed to parse period',
                    error: 'periodId=$periodId, start=$start, end=$end',
                  );
                }
              }

              final dynamic activeVal = attributes['is_active'];
              if (activeVal != null) {
                activeFlagsByDay
                    .putIfAbsent(dayName, () => <bool>[])
                    .add(_parseIsActive(activeVal));
              }
            } catch (error, stackTrace) {
              skippedMalformed++;
              logger.e(
                'Exception parsing salon shift entry',
                error: error,
                stackTrace: stackTrace,
              );
            }
          }

          logger.i(
            'Salon shifts parsing stats: total=$totalEntries, successful=$successfullyParsed, '
            'skipped_no_day=$skippedNoDayName, skipped_no_period=$skippedNoPeriod, '
            'skipped_malformed=$skippedMalformed',
          );

          if (skippedNoDayName > 0 ||
              skippedNoPeriod > 0 ||
              skippedMalformed > 0) {
            Sentry.captureMessage(
              'Some salon shifts were skipped during parsing',
              level: SentryLevel.warning,
              hint: Hint.withMap(<String, dynamic>{
                'total': totalEntries,
                'successful': successfullyParsed,
                'skipped_no_day_name': skippedNoDayName,
                'skipped_no_period': skippedNoPeriod,
                'skipped_malformed': skippedMalformed,
                'countryCode': countryCode,
              }),
            );
          }

          // Consolidate active flags into isOpen map for salon-level data
          for (final MapEntry<String, List<bool>> e
              in activeFlagsByDay.entries) {
            isOpenByDay[e.key] = e.value.isNotEmpty
                ? e.value.every((bool v) => v)
                : (isOpenByDay[e.key] ?? false);
          }

          // Build WeekDay list
          List<WeekDay> weekDays = <WeekDay>[];

          for (final MapEntry<String, List<Period>> e in periodsByDay.entries) {
            final int dayIndex = DateTimeUtils.weekDays.indexWhere(
              (String d) => d.toLowerCase() == e.key.toLowerCase(),
            );
            WeekDay wd = WeekDay(
              index: dayIndex >= 0 ? dayIndex : 0,
              name: e.key,
              periods: e.value,
              isOpen: isOpenByDay[e.key] ?? true,
              userId: null,
            );
            weekDays.add(wd);
          }

          // Add days with isOpen but no periods
          for (final MapEntry<String, bool> e in isOpenByDay.entries) {
            if (!periodsByDay.containsKey(e.key)) {
              WeekDay wd = WeekDay.fromString(
                dayName: e.key,
                periods: <String>[],
                isUtc: false,
              );
              wd = wd.copyWith(isOpen: e.value, userId: null);
              weekDays.add(wd);
            }
          }

          // Ensure all week days are present
          final List<WeekDay> completeWeek = <WeekDay>[];
          for (int i = 0; i < DateTimeUtils.weekDays.length; i++) {
            final String canonicalDay = DateTimeUtils.weekDays[i];
            WeekDay? existingDay;
            for (final WeekDay wd in weekDays) {
              if (wd.name.toLowerCase() == canonicalDay.toLowerCase()) {
                existingDay = wd;
                break;
              }
            }

            if (existingDay != null) {
              completeWeek.add(existingDay);
            } else {
              WeekDay wd = WeekDay.fromString(
                dayName: canonicalDay,
                periods: <String>[],
                isUtc: false,
              );
              wd = wd.copyWith(userId: null);
              completeWeek.add(wd);
            }
          }

          weekDays = completeWeek;

          // Reorder to start on Sunday
          const String desiredStartDay = 'sunday';
          final int desiredIndex = DateTimeUtils.weekDays.indexWhere(
            (String d) => d.toLowerCase() == desiredStartDay,
          );
          if (desiredIndex > 0 && weekDays.isNotEmpty) {
            final List<WeekDay> rotated = <WeekDay>[];
            for (int i = 0; i < weekDays.length; i++) {
              rotated.add(weekDays[(desiredIndex + i) % weekDays.length]);
            }
            weekDays = rotated;
          }

          logger.i('Fetched working hours: $weekDays');

          // Cache and return
          await _localSalonDataSource.cacheWorkingHours(weekDays);
          return Right<ApiException, List<WeekDay>>(weekDays);
        }

        return const Right<ApiException, List<WeekDay>>(<WeekDay>[]);
      } else {
        return Left<ApiException, List<WeekDay>>(
          UnknownException(message: response['message'], url: endpoint),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while getting salon working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting salon working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get working hours grouped by user ID.
  ///
  /// Returns a map where:
  /// - Key is the user ID (as String)
  /// - Value is the list of WeekDay for that user
  ///
  /// The salon owner's working hours (where user_id matches the salon owner)
  /// represent the default salon working hours.
  Future<Either<ApiException, Map<String, List<WeekDay>>>>
  getWorkingHoursByUser() async {
    final String endpoint = '${Endpoints.shifts}/users/effective';

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // For offline, return cached salon hours under empty key
        final Either<ApiException, List<WeekDay>> cachedResult =
            await _localSalonDataSource.getCachedWorkingHours();
        return cachedResult.fold(
          (ApiException l) => Left<ApiException, Map<String, List<WeekDay>>>(l),
          (List<WeekDay> r) => Right<ApiException, Map<String, List<WeekDay>>>(
            <String, List<WeekDay>>{'': r},
          ),
        );
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: endpoint,
            // queryParameters: <String, dynamic>{'type': 'custom_user_shift'},
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // Get salon's country code for timezone conversions
      final String? countryCode = _getSalonCountryCode();

      if (response['data'] != null) {
        final dynamic data = response['data'];

        // Only new list-based format supports user grouping
        if (data is List) {
          // Group entries by user_id
          // Key: userId -> Map of dayName -> List of Period objects (with IDs)
          final Map<String, Map<String, List<Period>>> periodsByUserAndDay =
              <String, Map<String, List<Period>>>{};
          final Map<String, Map<String, bool>> isOpenByUserAndDay =
              <String, Map<String, bool>>{};
          final Map<String, Map<String, List<bool>>> activeFlagsByUserAndDay =
              <String, Map<String, List<bool>>>{};

          int totalEntries = 0;
          int skippedNoDayName = 0;
          int skippedNoPeriod = 0;
          int skippedMalformed = 0;
          int successfullyParsed = 0;

          for (final dynamic entry in data) {
            totalEntries++;
            try {
              final Map<dynamic, dynamic> entryMap =
                  entry as Map<dynamic, dynamic>;

              // Two possible shapes:
              // 1) legacy/resource format: entry has `attributes` map (existing handling)
              // 2) new per-user format from `/shifts/users/effective`: entry has `user_id` and `shifts` list
              if (entryMap.containsKey('attributes')) {
                final Map<String, dynamic> attributes =
                    entryMap['attributes'] as Map<String, dynamic>? ??
                    <String, dynamic>{};

                // Period ID is at entry level, fallback to attributes
                final String? periodId =
                    entryMap['id']?.toString() ?? attributes['id']?.toString();

                final String dayNameFromApi =
                    (attributes['name_of_day'] ?? attributes['day_name'] ?? '')
                        .toString();

                // Get user_id, defaulting to empty string if not present
                final String userId = (attributes['user_id']?.toString()) ?? '';

                final String start = attributes['start_time']?.toString() ?? '';
                final String end = attributes['end_time']?.toString() ?? '';

                final String? dayName = _inferDayNameFromStart(
                  start,
                  fallbackDayName: dayNameFromApi,
                  countryCode: countryCode,
                );
                if (dayName == null || dayName.isEmpty) {
                  skippedNoDayName++;
                  logger.w(
                    'Skipped specialist shift entry: could not determine day name',
                    error:
                        'userId=$userId, periodId=$periodId, dayNameFromApi=$dayNameFromApi, start=$start',
                  );
                  continue;
                }

                // Initialize maps for this user if needed
                periodsByUserAndDay.putIfAbsent(
                  userId,
                  () => <String, List<Period>>{},
                );
                isOpenByUserAndDay.putIfAbsent(userId, () => <String, bool>{});

                if (start.isNotEmpty && end.isNotEmpty) {
                  // Parse times and create Period with ID
                  final Period? period = _parsePeriodWithId(
                    start: start,
                    end: end,
                    periodId: periodId,
                    userId: userId.isNotEmpty ? userId : null,
                    type: attributes['type']?.toString(),
                    countryCode: countryCode,
                  );
                  if (period != null) {
                    periodsByUserAndDay[userId]!
                        .putIfAbsent(dayName, () => <Period>[])
                        .add(period);
                    successfullyParsed++;
                  } else {
                    skippedNoPeriod++;
                    logger.w(
                      'Skipped specialist shift entry: failed to parse period',
                      error:
                          'userId=$userId, periodId=$periodId, start=$start, end=$end',
                    );
                  }
                }

                final dynamic aActive = attributes['is_active'];
                if (aActive != null) {
                  activeFlagsByUserAndDay
                      .putIfAbsent(userId, () => <String, List<bool>>{})
                      .putIfAbsent(dayName, () => <bool>[])
                      .add(_parseIsActive(aActive));
                }
              } else if (entryMap.containsKey('user_id') &&
                  entryMap.containsKey('shifts')) {
                // New per-user grouped format
                final String userId = entryMap['user_id']?.toString() ?? '';
                final List<dynamic> shifts =
                    (entryMap['shifts'] as List<dynamic>?) ?? <dynamic>[];

                // Initialize maps for this user
                periodsByUserAndDay.putIfAbsent(
                  userId,
                  () => <String, List<Period>>{},
                );
                isOpenByUserAndDay.putIfAbsent(userId, () => <String, bool>{});

                for (final dynamic s in shifts) {
                  try {
                    final Map<String, dynamic> shift =
                        s as Map<String, dynamic>;
                    final String? periodId = shift['id']?.toString();
                    final String dayNameFromApi =
                        (shift['name_of_day'] ?? shift['day_name'] ?? '')
                            .toString();

                    final String start = shift['start_time']?.toString() ?? '';
                    final String end = shift['end_time']?.toString() ?? '';

                    final String? dayName = _inferDayNameFromStart(
                      start,
                      fallbackDayName: dayNameFromApi,
                      countryCode: countryCode,
                    );
                    if (dayName == null || dayName.isEmpty) {
                      skippedNoDayName++;
                      logger.w(
                        'Skipped specialist shift in grouped format: could not determine day name',
                        error:
                            'userId=$userId, periodId=$periodId, dayNameFromApi=$dayNameFromApi, start=$start',
                      );
                      continue;
                    }

                    if (start.isNotEmpty && end.isNotEmpty) {
                      final Period? period = _parsePeriodWithId(
                        start: start,
                        end: end,
                        periodId: periodId,
                        userId: userId.isNotEmpty ? userId : null,
                        type: shift['type']?.toString(),
                        countryCode: countryCode,
                      );
                      if (period != null) {
                        periodsByUserAndDay[userId]!
                            .putIfAbsent(dayName, () => <Period>[])
                            .add(period);
                        successfullyParsed++;
                      } else {
                        skippedNoPeriod++;
                        logger.w(
                          'Skipped specialist shift in grouped format: failed to parse period',
                          error:
                              'userId=$userId, periodId=$periodId, start=$start, end=$end',
                        );
                      }
                    }

                    final dynamic sActive = shift['is_active'];
                    if (sActive != null) {
                      activeFlagsByUserAndDay
                          .putIfAbsent(userId, () => <String, List<bool>>{})
                          .putIfAbsent(dayName, () => <bool>[])
                          .add(_parseIsActive(sActive));
                    }
                  } catch (error, stackTrace) {
                    skippedMalformed++;
                    logger.e(
                      'Exception parsing specialist shift in grouped format',
                      error: error,
                      stackTrace: stackTrace,
                    );
                  }
                }
              }
            } catch (error, stackTrace) {
              skippedMalformed++;
              logger.e(
                'Exception parsing specialist shift entry',
                error: error,
                stackTrace: stackTrace,
              );
            }
          }

          logger.i(
            'Specialist shifts parsing stats: total=$totalEntries, successful=$successfullyParsed, '
            'skipped_no_day=$skippedNoDayName, skipped_no_period=$skippedNoPeriod, '
            'skipped_malformed=$skippedMalformed',
          );

          if (skippedNoDayName > 0 ||
              skippedNoPeriod > 0 ||
              skippedMalformed > 0) {
            Sentry.captureMessage(
              'Some specialist shifts were skipped during parsing',
              level: SentryLevel.warning,
              hint: Hint.withMap(<String, dynamic>{
                'total': totalEntries,
                'successful': successfullyParsed,
                'skipped_no_day_name': skippedNoDayName,
                'skipped_no_period': skippedNoPeriod,
                'skipped_malformed': skippedMalformed,
                'countryCode': countryCode,
              }),
            );
          }

          for (final String userId in activeFlagsByUserAndDay.keys) {
            final Map<String, List<bool>> map =
                activeFlagsByUserAndDay[userId]!;
            for (final MapEntry<String, List<bool>> e in map.entries) {
              isOpenByUserAndDay[userId] ??= <String, bool>{};
              isOpenByUserAndDay[userId]![e.key] = e.value.isNotEmpty
                  ? e.value.every((bool v) => v)
                  : (isOpenByUserAndDay[userId]?[e.key] ?? false);
            }
          }

          // Build the result map
          final Map<String, List<WeekDay>> result = <String, List<WeekDay>>{};

          for (final String userId in periodsByUserAndDay.keys) {
            final Map<String, List<Period>> periodsByDay =
                periodsByUserAndDay[userId]!;
            final Map<String, bool> isOpenByDay =
                isOpenByUserAndDay[userId] ?? <String, bool>{};

            List<WeekDay> userWeekDays = <WeekDay>[];

            // Create WeekDay entries from collected periods (with IDs)
            for (final MapEntry<String, List<Period>> e
                in periodsByDay.entries) {
              // Get the day index from the canonical list
              final int dayIndex = DateTimeUtils.weekDays.indexWhere(
                (String d) => d.toLowerCase() == e.key.toLowerCase(),
              );
              WeekDay wd = WeekDay(
                index: dayIndex >= 0 ? dayIndex : 0,
                name: e.key,
                periods: e.value, // Already Period objects with IDs
                isOpen: isOpenByDay[e.key] ?? true,
                userId: userId.isNotEmpty ? userId : null,
              );
              userWeekDays.add(wd);
            }

            // Ensure days that have isOpen but no periods are included
            for (final MapEntry<String, bool> e in isOpenByDay.entries) {
              if (!periodsByDay.containsKey(e.key)) {
                WeekDay wd = WeekDay.fromString(
                  dayName: e.key,
                  periods: <String>[],
                  isUtc: false,
                );
                wd = wd.copyWith(
                  isOpen: e.value,
                  userId: userId.isNotEmpty ? userId : null,
                );
                userWeekDays.add(wd);
              }
            }

            // Ensure all week days are present with proper canonical ordering
            final List<WeekDay> completeWeek = <WeekDay>[];
            for (int i = 0; i < DateTimeUtils.weekDays.length; i++) {
              final String canonicalDay = DateTimeUtils.weekDays[i];

              // Find existing day by matching canonical name (case-insensitive)
              WeekDay? existingDay;
              for (final WeekDay wd in userWeekDays) {
                if (wd.name.toLowerCase() == canonicalDay.toLowerCase()) {
                  existingDay = wd;
                  break;
                }
              }

              if (existingDay != null) {
                // Use existing day from API
                completeWeek.add(existingDay);
              } else {
                // Create day for missing weekday
                WeekDay wd = WeekDay.fromString(
                  dayName: canonicalDay,
                  periods: <String>[],
                  isUtc: false,
                );
                wd = wd.copyWith(userId: userId.isNotEmpty ? userId : null);
                completeWeek.add(wd);
              }
            }

            userWeekDays = completeWeek;

            // Reorder week to start on Sunday (rotate from Monday-based to Sunday-based)
            const String desiredStartDay = 'sunday';
            final int desiredIndex = DateTimeUtils.weekDays.indexWhere(
              (String d) => d.toLowerCase() == desiredStartDay,
            );
            if (desiredIndex > 0 && userWeekDays.isNotEmpty) {
              final List<WeekDay> rotated = <WeekDay>[];
              for (int i = 0; i < userWeekDays.length; i++) {
                rotated.add(
                  userWeekDays[(desiredIndex + i) % userWeekDays.length],
                );
              }
              userWeekDays = rotated;
            }

            result[userId] = userWeekDays;
          }

          return Right<ApiException, Map<String, List<WeekDay>>>(result);
        }

        // Legacy format - return empty map
        return const Right<ApiException, Map<String, List<WeekDay>>>(
          <String, List<WeekDay>>{},
        );
      } else {
        return Left<ApiException, Map<String, List<WeekDay>>>(
          UnknownException(message: response['message'], url: endpoint),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while getting working hours by user',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, List<WeekDay>>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting working hours by user',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, List<WeekDay>>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get [SalonSettings] data.
  Future<Either<ApiException, SalonSettings>> getSalonSettings() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localSalonDataSource.getCachedSalonSettings();
      } else {
        final Map<String, dynamic> response = await apiBaseHelper
            .get(endpoint: Endpoints.settings)
            .then(
              (Response<dynamic> value) => value.data ?? <String, dynamic>{},
            );

        bool isAvailable = true;
        bool enableBookWithoutService = false;
        bool autoCheckTax = false;
        Currency salonSettingsCurrency = const FiatUsd();
        ServicesOrderOption servicesOrderOption =
            ServicesOrderOption.mostSelling;
        double tax = 0;
        bool autoSendInvoice = true;
        int userCancellationHours = 0;
        int autoBanTimes = 0;
        int autoBanDays = 0;
        int availabilitySlotDuration = 0;

        if (response['settings'] != null) {
          for (final dynamic element
              in (response['settings'] as List<dynamic>)) {
            final Map<String, dynamic> map = (element as Map<String, dynamic>);

            switch (map['name']) {
              case 'is_available':
                isAvailable = map['val'] == 'true';
                break;
              case 'booking_way':
                enableBookWithoutService = map['val'] == 'true';
                break;
              case 'check_auto_tax':
                autoCheckTax = map['val'] == 'true';
                break;
              case 'sort':
                servicesOrderOption = map['val'] == 'most_popular'
                    ? ServicesOrderOption.mostSelling
                    : ServicesOrderOption.custom;
                break;
              case 'currency':
                final String? currencyCode = map['val'] as String?;
                if (currencyCode.isNotBlank) {
                  salonSettingsCurrency = FiatCurrency.fromCode(
                    currencyCode ?? '',
                  );
                }
                break;
              case 'tax':
                tax = double.tryParse(map['val']) ?? 0.0;
                break;

              case 'user_cancellation_hours':
                userCancellationHours =
                    int.tryParse(map['val']?.toString() ?? '') ?? 24;
                break;

              case 'auto_ban_times':
                autoBanTimes = int.tryParse(map['val']?.toString() ?? '') ?? 0;
                break;

              case 'auto_ban_days':
                autoBanDays = int.tryParse(map['val']?.toString() ?? '') ?? 0;
                break;

              case 'auto_send_invoices':
                autoSendInvoice = map['val'] == 'true';
                break;

              case 'booking_explore_days':
                availabilitySlotDuration =
                    int.tryParse(map['val']?.toString() ?? '') ?? 7;
                break;
            }
          }
          final SalonSettings salonSettings = SalonSettings(
            tax: tax,
            autoCheckTax: autoCheckTax,
            enableBookWithoutService: enableBookWithoutService,
            isAvailable: isAvailable,
            servicesOrderOption: servicesOrderOption,
            currency: salonSettingsCurrency,
            autoSendInvoice: autoSendInvoice,
            userCancellationHours: userCancellationHours,
            autoBanTimes: autoBanTimes,
            autoBanDays: autoBanDays,
            availabilitySlotDuration: availabilitySlotDuration,
          );

          await _localSalonDataSource.cacheSalonSettings(salonSettings);

          return Right<ApiException, SalonSettings>(salonSettings);
        } else {
          return Left<ApiException, SalonSettings>(
            UnknownException(
              message: response['message'] ?? LocaleKeys.error_happened.tr(),
              url: Endpoints.settings,
            ),
          );
        }
      }
    } on ApiException catch (error) {
      logger.e('ApiException: $error');
      return Left<ApiException, SalonSettings>(error);
    } catch (error) {
      logger.e('UnknownException: $error');
      return Left<ApiException, SalonSettings>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  /// Update [SalonSettings] data.
  ///
  Future<Either<ApiException, void>> updateSalonSettings(
    SalonSettings salonSettings,
  ) async {
    try {
      await apiBaseHelper.post(
        endpoint: Endpoints.settings,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(<String, dynamic>{
          'is_available': salonSettings.isAvailable,
          'booking_way': salonSettings.enableBookWithoutService,
          'check_auto_tax': salonSettings.autoCheckTax,
          'currency': salonSettings.currency.code,
          'sort': salonSettings.servicesOrderOption.isMostSelling
              ? 'most_popular'
              : 'custom',
          'tax': salonSettings.tax.toString(),
          'auto_send_invoices': salonSettings.autoSendInvoice,
          'user_cancellation_hours': salonSettings.userCancellationHours,
          'auto_ban_times': salonSettings.autoBanTimes,
          'auto_ban_days': salonSettings.autoBanDays,
          'booking_explore_days': salonSettings.availabilitySlotDuration,
        }),
      );

      await _localSalonDataSource.cacheSalonSettings(salonSettings);

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      logger.e('ApiException: $error');
      return Left<ApiException, void>(error);
    } catch (error) {
      logger.e('UnknownException: $error');
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  /// Delete salon.
  ///
  Future<Either<ApiException, void>> deleteSalon() async {
    try {
      await apiBaseHelper.post(endpoint: Endpoints.deactivateSalon);

      await _localSalonDataSource.clearCachedSalonSettings();

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.deactivateSalon,
        ),
      );
    }
  }

  /// Parses time strings into a Period object with an optional ID.
  ///
  /// [start] - Start time string (e.g., "09:00" or "09:00:00")
  /// [end] - End time string (e.g., "17:00" or "17:00:00")
  /// [periodId] - Optional period ID from the API
  /// [userId] - Optional user ID for the period
  /// [countryCode] - Salon's country code for timezone conversion
  Period? _parsePeriodWithId({
    required String start,
    required String end,
    String? periodId,
    String? userId,
    String? type,
    String? countryCode,
  }) {
    try {
      final tz.TZDateTime? fromTime = _timezoneService.parseToLocalTime(
        start,
        countryCode,
      );
      final tz.TZDateTime? toTime = _timezoneService.parseToLocalTime(
        end,
        countryCode,
      );

      if (fromTime == null) {
        logger.w(
          'Failed to parse start time in _parsePeriodWithId',
          error:
              'start=$start, countryCode=$countryCode, userId=$userId, periodId=$periodId',
        );
        Sentry.captureMessage(
          'Failed to parse shift start time',
          level: SentryLevel.warning,
          hint: Hint.withMap(<String, dynamic>{
            'start': start,
            'countryCode': countryCode,
            'userId': userId,
            'periodId': periodId,
          }),
        );
        return null;
      }

      if (toTime == null) {
        logger.w(
          'Failed to parse end time in _parsePeriodWithId',
          error:
              'end=$end, countryCode=$countryCode, userId=$userId, periodId=$periodId',
        );
        Sentry.captureMessage(
          'Failed to parse shift end time',
          level: SentryLevel.warning,
          hint: Hint.withMap(<String, dynamic>{
            'end': end,
            'countryCode': countryCode,
            'userId': userId,
            'periodId': periodId,
          }),
        );
        return null;
      }

      return Period(
        from: fromTime,
        to: toTime,
        id: periodId,
        userId: userId,
        type: PeriodTypeHelper.fromString(type),
      );
    } catch (error, stackTrace) {
      logger.e(
        'Exception in _parsePeriodWithId',
        error: error,
        stackTrace: stackTrace,
      );
      Sentry.captureException(
        error,
        stackTrace: stackTrace,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'SalonRepository._parsePeriodWithId',
          'start': start,
          'end': end,
          'countryCode': countryCode,
          'userId': userId,
          'periodId': periodId,
        }),
      );
      return null;
    }
  }

  /// Infer a canonical day name from the start time string.
  ///
  /// Requirement:
  /// - Convert to salon timezone first.
  /// - Then determine the day based on the date of the parsed time.
  String? _inferDayNameFromStart(
    String start, {
    required String fallbackDayName,
    String? countryCode,
  }) {
    if (start.isNotEmpty) {
      final tz.TZDateTime? salonTime = _timezoneService.parseToLocalTime(
        start,
        countryCode,
      );
      if (salonTime != null) {
        return _dayNameFromDateTime(salonTime);
      } else {
        logger.w(
          'Failed to infer day name from start time, using fallback',
          error:
              'start=$start, countryCode=$countryCode, fallback=$fallbackDayName',
        );
      }
    }

    return fallbackDayName.isNotEmpty ? fallbackDayName : null;
  }

  /// Convert a DateTime to a canonical weekday name used by the backend.
  ///
  /// Uses Sunday-start mapping (`weekday % 7`) to match the rest of the app.
  /// [useSalonTime] - if true, assumes dt is already in salon timezone; if false, uses UTC
  String _dayNameFromDateTime(DateTime dt) {
    final int idx = dt.weekday % 7; // Sunday => 0
    if (idx >= 0 && idx < DateTimeUtils.weekDays.length) {
      return DateTimeUtils.weekDays[idx];
    }
    return DateTimeUtils.weekDays.isNotEmpty
        ? DateTimeUtils.weekDays.first
        : 'sunday';
  }

  /// Format a [DateTime] using the salon timezone and return server UTC-formatted string.
  ///
  /// If salon country code is not available, falls back to converting [dt] to UTC
  /// and using the `toServerDateTimeOnlyFormat` extension.
  String _formatToServerTimezone(DateTime dt) {
    final String? salonCountry = _getSalonCountryCode();
    if (salonCountry == null) {
      return dt.toUtc().toServerDateTimeOnlyFormat;
    }

    final tz.Location location = _timezoneService.getLocationForCountry(
      salonCountry,
    );

    if (dt is tz.TZDateTime) {
      return _timezoneService.formatToServerTime(dt);
    }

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

    return _timezoneService.formatToServerTime(salonLocal);
  }

  /// Get the salon's public invitation URL.
  ///
  /// Returns the invitation URL string that can be shared for users to join the salon.
  Future<Either<ApiException, String>> getSalonPublicInvitationUrl() async {
    final String endpoint = '$salonsEndpoint/urls/invitations';

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      final String? url = response.data?['full_url'];
      if (url == null) {
        return Left<ApiException, String>(
          UnknownException(
            message: 'Invalid response: missing url',
            url: endpoint,
          ),
        );
      }

      return Right<ApiException, String>(url);
    } on ApiException catch (error) {
      return Left<ApiException, String>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, String>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get list of salon invitations.
  ///
  /// Returns a list of invitations sent by the salon to users as `InvitationRequest` models.
  Future<Either<ApiException, List<InvitationRequest>>>
  getSalonInvitations() async {
    final String endpoint = '${Endpoints.users}/invitations';

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      final List<dynamic>? data = response.data?['data'] as List<dynamic>?;
      if (data == null) {
        return const Right<ApiException, List<InvitationRequest>>(
          <InvitationRequest>[],
        );
      }

      final List<InvitationRequest> invitations = data
          .map(
            (dynamic e) =>
                InvitationRequest.fromResponse(e as Map<String, dynamic>),
          )
          .toList();

      return Right<ApiException, List<InvitationRequest>>(invitations);
    } on ApiException catch (error) {
      logger.e('Error while fetching salon invitations', error: error);
      return Left<ApiException, List<InvitationRequest>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Unknown error while fetching salon invitations',
        error: error,
        stackTrace: stackTrace,
      );
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, List<InvitationRequest>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get list of invitations for the current user.
  ///
  /// Returns a list of invitations the user has received from salons as `InvitationRequest` models.
  Future<Either<ApiException, List<InvitationRequest>>>
  getUserInvitations() async {
    final String endpoint = '$salonsEndpoint/invitations';

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      final List<dynamic>? data = response.data?['data'] as List<dynamic>?;
      if (data == null) {
        return const Right<ApiException, List<InvitationRequest>>(
          <InvitationRequest>[],
        );
      }

      final List<InvitationRequest> invitations = data
          .map(
            (dynamic e) =>
                InvitationRequest.fromResponse(e as Map<String, dynamic>),
          )
          .toList();

      return Right<ApiException, List<InvitationRequest>>(invitations);
    } on ApiException catch (error) {
      logger.e('Error while fetching user invitations', error: error);
      return Left<ApiException, List<InvitationRequest>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while fetching user invitations',
        error: error,
        stackTrace: stackTrace,
      );
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, List<InvitationRequest>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get a salon invitation by its private code or URL.
  ///
  /// The [code] is typically the private identifier or URL fragment
  /// shared by the salon. This method returns the corresponding
  /// [InvitationRequest] when available.
  Future<Either<ApiException, InvitationRequest>> getInvitationByPrivateCode({
    required String code,
  }) async {
    final String endpoint = '$salonsEndpoint/invitations/invitation';

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        body: FormData.fromMap(<String, dynamic>{'private_url': code}),
      );

      final Map<String, dynamic>? data =
          response.data?['data'] as Map<String, dynamic>?;
      if (data == null) {
        return Left<ApiException, InvitationRequest>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }

      final InvitationRequest invitation = InvitationRequest.fromResponse(data);
      return Right<ApiException, InvitationRequest>(invitation);
    } on ApiException catch (error) {
      return Left<ApiException, InvitationRequest>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, InvitationRequest>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Normalize and build a `Salon` from a loose/legacy map shape.
  /// Handles: int id, alternate image keys, string `location` → `PlaceGeometry`,
  /// literal `"null"` address_description, and provides safe defaults.
  Salon _salonFromLooseMap(Map<String, dynamic> src) {
    final Map<String, dynamic> m = Map<String, dynamic>.from(src);

    final String? id = m['id']?.toString();
    final String name = (m['name'] ?? m['title'])?.toString() ?? '';

    final String? imageRaw =
        (m['image'] ?? m['image_path'] ?? m['img'] ?? m['img_url'])?.toString();
    final String? imagePath = (imageRaw?.trim().isNotEmpty ?? false)
        ? imageRaw
        : null;

    // Treat literal "null" (string) address_description as absent when present
    if (m['address_description'] is String &&
        (m['address_description'] as String).trim().toLowerCase() == 'null') {
      m.remove('address_description');
    }

    PlaceGeometry? placeGeometry;
    final dynamic locRaw = m['location'] ?? m['place_geometry'];
    if (locRaw != null) {
      if (locRaw is String && locRaw.isNotEmpty) {
        try {
          placeGeometry = PlaceGeometry.fromString(locRaw);
        } catch (_) {
          // fall back to null
        }
      } else if (locRaw is Map) {
        placeGeometry = PlaceGeometry.fromJson(
          Map<String, dynamic>.from(locRaw),
        );
      }
    }

    final List<WeekDay> weekDays = (m['week_days'] is List)
        ? List<WeekDay>.from(
            (m['week_days'] as List).map((x) => WeekDay.fromMap(x)),
          )
        : <WeekDay>[];

    final List<String> specialists = (m['specialists'] is List)
        ? List<String>.from((m['specialists'] as List).map((e) => e.toString()))
        : <String>[];

    final List<String> services = (m['services'] is List)
        ? List<String>.from((m['services'] as List).map((e) => e.toString()))
        : <String>[];

    final List<String> servicesPackages = (m['services_packages'] is List)
        ? List<String>.from(
            (m['services_packages'] as List).map((e) => e.toString()),
          )
        : <String>[];

    final List<User>? users = (m['users'] is List)
        ? List<User>.from(
            (m['users'] as List).map(
              (x) => User.fromJson(x as Map<String, dynamic>),
            ),
          )
        : null;

    final SubscriptionRecord? subscription = m['subscription'] is Map
        ? SubscriptionRecord.fromJson(m['subscription'])
        : null;

    final MembershipRecord? membership =
        (m['membership'] is Map && (m['membership'] as Map).isNotEmpty)
        ? MembershipRecord.fromJson(m['membership'])
        : null;

    return Salon(
      id: id,
      name: name,
      status: SalonStatus.fromString(m['status']?.toString() ?? 'active'),
      organizationId: m['organization_id']?.toString(),
      organizationStatus: SalonStatus.fromString(
        m['organization_status']?.toString() ?? 'active',
      ),
      imagePath: imagePath,
      commercialRegisterUrl:
          m['commercial_register_url']?.toString() ??
          m['commercial_register']?.toString(),
      countryCode: m['country_code']?.toString() ?? m['country']?.toString(),
      specialists: specialists,
      users: users,
      services: services,
      servicesPackages: servicesPackages,
      weekDays: weekDays,
      placeGeometry: placeGeometry,
      subscription: subscription,
      membership: membership,
    );
  }

  /// Get a salon by its public code or URL.
  ///
  /// The [code] is typically the public identifier or URL fragment
  /// shared by the salon. This method returns the corresponding
  /// [Salon] when available.
  Future<Either<ApiException, Salon>> getSalonByPublicCode({
    required String code,
  }) async {
    final String endpoint = '$salonsEndpoint/url/public';

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        queryParameters: <String, dynamic>{'url': code},
      );

      final dynamic resp = response.data ?? <String, dynamic>{};
      logger.d('getSalonByPublicCode response: $resp');

      // Try to parse with the flexible response mapper first (handles JSON:API or other shapes)
      try {
        final Salon salon = Salon.fromResponse(resp);
        logger.i('getSalonByPublicCode: parsed via Salon.fromResponse');
        return Right<ApiException, Salon>(salon);
      } catch (e, st) {
        logger.w(
          'Salon.fromResponse failed, attempting fallback parsing',
          error: e,
          stackTrace: st,
        );
      }

      // If the API returned a `data` map with direct fields (legacy/simple shape), try Salon.fromMap
      final Map<String, dynamic>? dataMap = (resp is Map && resp['data'] is Map)
          ? Map<String, dynamic>.from(resp['data'] as Map)
          : (resp is Map<String, dynamic> ? resp : null);

      if (dataMap != null) {
        try {
          final Salon salon = _salonFromLooseMap(dataMap);
          logger.i('getSalonByPublicCode: parsed via _salonFromLooseMap');
          return Right<ApiException, Salon>(salon);
        } catch (e, st) {
          logger.w('Failed to parse loose salon map', error: e, stackTrace: st);
          return Left<ApiException, Salon>(
            UnknownException(
              message: LocaleKeys.error_happened.tr(),
              url: endpoint,
            ),
          );
        }
      }

      logger.w(
        'getSalonByPublicCode: unexpected response shape, unable to parse',
      );
      return Left<ApiException, Salon>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, Salon>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Send a join request to a salon
  ///
  Future<Either<ApiException, void>> sendJoinSalonRequest({
    required String url,
  }) async {
    final String endpoint = '${Endpoints.users}/invitations/join';

    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        body: FormData.fromMap(<String, dynamic>{'url': url}),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Manage a user invitation (accept/reject).
  ///
  /// Parameters:
  /// - [invitationId] is the ID of the invitation to manage.
  /// - [action] is the action to perform ('accept' or 'reject').
  Future<Either<ApiException, void>> manageUserInvitation({
    required String invitationId,
    required InvitationRequestResponse action,
  }) async {
    const String endpoint = '${Endpoints.users}/invitations/manage';

    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        body: FormData.fromMap(<String, dynamic>{
          'private_url': invitationId,
          'action': action.name,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Manage a salon invitation (accept/reject).
  ///
  /// Parameters:
  /// - [invitationId] is the ID of the invitation to manage.
  /// - [action] is the action to perform ('accept' or 'reject').
  Future<Either<ApiException, void>> manageSalonInvitation({
    required String invitationId,
    required InvitationRequestResponse action,
  }) async {
    final String endpoint = '$salonsEndpoint/invitations/manage';

    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        body: FormData.fromMap(<String, dynamic>{
          'invitation_id': invitationId,
          'action': action.name,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// User selects an active salon.
  ///
  /// Parameters:
  /// - [salonId] is the ID of the salon to set as active.
  Future<Either<ApiException, void>> selectActiveSalon({
    required String salonId,
  }) async {
    const String endpoint = '${Endpoints.users}/salons/active';

    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        body: FormData.fromMap(<String, dynamic>{'salon_id': salonId}),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      Sentry.captureException(error, stackTrace: stackTrace);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }
}
