import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

part 'services_bulk_editing_state.dart';

class BulkEditableService extends Equatable {
  final Service original;
  final String name;
  final String description;
  final Duration duration;
  final double price;
  final bool isActive;
  final MultipartFile? image;

  /// True for services that were imported from a file and do not yet exist on
  /// the server. They will be created (POST) instead of updated (PATCH) on
  /// submit, and are always considered "changed" so they pass validation.
  final bool isNew;

  const BulkEditableService({
    required this.original,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    required this.isActive,
    this.image,
    this.isNew = false,
  });

  factory BulkEditableService.fromService(Service service) =>
      BulkEditableService(
        original: service,
        name: service.name,
        description: service.description ?? '',
        duration: service.duration,
        price: service.price,
        isActive: service.isActive,
        image: null,
      );

  factory BulkEditableService.newService(Service service) =>
      BulkEditableService(
        original: service,
        name: service.name,
        description: service.description ?? '',
        duration: service.duration,
        price: service.price,
        isActive: service.isActive,
        isNew: true,
      );

  String get id => original.id;

  bool get isChanged =>
      isNew ||
      name.trim() != original.name.trim() ||
      description.trim() != (original.description ?? '').trim() ||
      duration != original.duration ||
      price != original.price ||
      isActive != original.isActive ||
      image != null;

  BulkEditableService copyWith({
    String? name,
    String? description,
    Duration? duration,
    double? price,
    bool? isActive,
    MultipartFile? image,
  }) => BulkEditableService(
    original: original,
    name: name ?? this.name,
    description: description ?? this.description,
    duration: duration ?? this.duration,
    price: price ?? this.price,
    isActive: isActive ?? this.isActive,
    image: image ?? this.image,
    isNew: isNew,
  );

  @override
  List<Object?> get props => <Object?>[
    original,
    name,
    description,
    duration,
    price,
    isActive,
    image,
    isNew,
  ];
}

class BulkEditablePackage extends Equatable {
  final ServicesPackage original;
  final String name;
  final String description;
  final Duration duration;
  final double price;
  final List<Service> services;
  final bool isActive;
  final MultipartFile? image;

  /// True for packages imported from a file that do not yet exist on
  /// the server. They will be created (POST) instead of updated (PATCH)
  /// on submit, and are always considered "changed" so they pass validation.
  final bool isNew;

  const BulkEditablePackage({
    required this.original,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    required this.services,
    required this.isActive,
    this.image,
    this.isNew = false,
  });

  factory BulkEditablePackage.fromPackage(ServicesPackage servicesPackage) =>
      BulkEditablePackage(
        original: servicesPackage,
        name: servicesPackage.name,
        description: servicesPackage.description ?? '',
        duration: servicesPackage.duration,
        price: servicesPackage.price,
        services: servicesPackage.services,
        isActive: servicesPackage.isActive,
        image: null,
      );

  factory BulkEditablePackage.newPackage(ServicesPackage servicesPackage) =>
      BulkEditablePackage(
        original: servicesPackage,
        name: servicesPackage.name,
        description: servicesPackage.description ?? '',
        duration: servicesPackage.duration,
        price: servicesPackage.price,
        services: servicesPackage.services,
        isActive: servicesPackage.isActive,
        isNew: true,
      );

  String get id => original.id;

  List<String> get selectedServicesIds =>
      services.map((Service service) => service.id).toList();

  bool get didServicesChange {
    final Set<String> oldIds = original.services
        .map((Service service) => service.id)
        .toSet();
    final Set<String> newIds = selectedServicesIds.toSet();
    return oldIds.length != newIds.length || !oldIds.containsAll(newIds);
  }

  bool get isChanged =>
      isNew ||
      name.trim() != original.name.trim() ||
      description.trim() != (original.description ?? '').trim() ||
      duration != original.duration ||
      price != original.price ||
      didServicesChange ||
      isActive != original.isActive ||
      image != null;

  BulkEditablePackage copyWith({
    String? name,
    String? description,
    Duration? duration,
    double? price,
    List<Service>? services,
    bool? isActive,
    MultipartFile? image,
  }) => BulkEditablePackage(
    original: original,
    name: name ?? this.name,
    description: description ?? this.description,
    duration: duration ?? this.duration,
    price: price ?? this.price,
    services: services ?? this.services,
    isActive: isActive ?? this.isActive,
    image: image ?? this.image,
    isNew: isNew,
  );

  @override
  List<Object?> get props => <Object?>[
    original,
    name,
    description,
    duration,
    price,
    services,
    isActive,
    image,
  ];
}

class ServicesBulkEditingCubit extends Cubit<ServicesBulkEditingState> {
  final ServicesRepository _servicesRepository;

  ServicesBulkEditingCubit({required ServicesRepository servicesRepository})
    : _servicesRepository = servicesRepository,
      super(const ServicesBulkEditingState());

  Future<void> load({
    List<Service>? initialServices,
    List<ServicesPackage>? initialPackages,

    /// When true, skip the remote fetch and only use [initialServices].
    /// Use this in import mode where the list already contains the new
    /// services and fetching would replace them with existing ones.
    bool skipFetch = false,

    /// When true (packages import mode), keep [initialPackages] as new
    /// package drafts but still fetch existing services from the repository
    /// so the services picker inside each package card is populated.
    bool importPackagesMode = false,
  }) async {
    // if caller provided initial data we may want to display it while we
    // fetch updated values, but we still want to show loading skeleton if the
    // lists themselves are empty. to simplify we clear the drafts at the start
    // of a fresh load so `null` indicates "waiting for network".
    emit(
      state.copyWith(
        // explicit null resets
        serviceDrafts: null,
        packageDrafts: null,
      ),
    );

    if (initialServices != null || initialPackages != null) {
      emit(
        state.copyWith(
          serviceDrafts: initialServices
              ?.map(
                skipFetch
                    ? BulkEditableService.newService
                    : BulkEditableService.fromService,
              )
              .toList(),
          packageDrafts: initialPackages
              ?.map(
                importPackagesMode
                    ? BulkEditablePackage.newPackage
                    : BulkEditablePackage.fromPackage,
              )
              .toList(),
        ),
      );
    }

    if (skipFetch) {
      // Services import mode: use only the provided services; ensure packages
      // list is non-null so the view doesn’t show a loading skeleton.
      emit(state.copyWith(packageDrafts: <BulkEditablePackage>[]));
      return;
    }

    // fetch from repository
    try {
      final List<Service> services = <Service>[];
      final List<ServicesPackage> packages = <ServicesPackage>[];
      final userPreferences =
          GetIt.I<UserSettingsCubit>().state.userPreferences;

      if (importPackagesMode) {
        // Packages import mode: only fetch services (for the picker);
        // keep the initial package drafts intact.
        await _servicesRepository
            .getAllServices(userPreferences: userPreferences)
            .then(
              (Either<ApiException, List<Service>> value) =>
                  value.fold((_) {}, (List<Service> r) => services.addAll(r)),
            );
        emit(
          state.copyWith(
            serviceDrafts: services
                .map(BulkEditableService.fromService)
                .toList(),
            // packageDrafts already set above – do not overwrite
          ),
        );
      } else {
        await Future.wait(<Future<void>>[
          _servicesRepository
              .getAllServices(userPreferences: userPreferences)
              .then(
                (Either<ApiException, List<Service>> value) =>
                    value.fold((_) {}, (List<Service> r) {
                      services.addAll(r);
                    }),
              ),
          _servicesRepository
              .getAllServicesPackages(userPreferences: userPreferences)
              .then(
                (Either<ApiException, List<ServicesPackage>> value) =>
                    value.fold((_) {}, (List<ServicesPackage> r) {
                      packages.addAll(r);
                    }),
              ),
        ]);

        emit(
          state.copyWith(
            serviceDrafts: services
                .map(BulkEditableService.fromService)
                .toList(),
            packageDrafts: packages
                .map(BulkEditablePackage.fromPackage)
                .toList(),
          ),
        );
      }

      logger.i(
        'Services and packages loaded for bulk editing. Services loaded: ${(state.serviceDrafts ?? const <BulkEditableService>[]).length}, Packages loaded: ${(state.packageDrafts ?? const <BulkEditablePackage>[]).length}',
      );
    } catch (e) {
      // ignore errors; view can show empty list
    }
  }

  Future<Either<String, void>> submitBulkChanges() async {
    final List<BulkEditableService> serviceDrafts =
        List<BulkEditableService>.from(
          state.serviceDrafts ?? const <BulkEditableService>[],
        );
    final List<BulkEditablePackage> packageDrafts =
        List<BulkEditablePackage>.from(
          state.packageDrafts ?? const <BulkEditablePackage>[],
        );

    // Split into services to create (imported) vs services to update (edited).
    final List<BulkEditableService> newServices =
        (state.serviceDrafts ?? const <BulkEditableService>[])
            .where((BulkEditableService service) => service.isNew)
            .toList();
    final List<BulkEditableService> changedServices =
        (state.serviceDrafts ?? const <BulkEditableService>[])
            .where(
              (BulkEditableService service) =>
                  service.isChanged && !service.isNew,
            )
            .toList();
    // Split packages into new (to create) vs changed existing (to update).
    final List<BulkEditablePackage> newPackages =
        (state.packageDrafts ?? const <BulkEditablePackage>[])
            .where((BulkEditablePackage p) => p.isNew)
            .toList();
    final List<BulkEditablePackage> changedPackages =
        (state.packageDrafts ?? const <BulkEditablePackage>[])
            .where(
              (BulkEditablePackage servicesPackage) =>
                  servicesPackage.isChanged && !servicesPackage.isNew,
            )
            .toList();
    emit(
      state.copyWith(requestStatus: RequestStatus.loading, errorMessage: null),
    );

    try {
      final List<Future<Either<ApiException, dynamic>>> operations =
          <Future<Either<ApiException, dynamic>>>[
            ...newServices.map(
              (BulkEditableService service) =>
                  _servicesRepository.createService(
                    service: service.original.copyWith(
                      name: service.name.trim(),
                      description: service.description.trim(),
                      duration: service.duration,
                      price: service.price,
                    ),
                    image: service.image,
                  ),
            ),
            ...changedServices.map(
              (BulkEditableService service) =>
                  _servicesRepository.updateService(
                    serviceId: service.id,
                    name: service.name.trim(),
                    description: service.description.trim(),
                    duration: service.duration,
                    price: service.price,
                    isActive: service.isActive,
                    image: service.image,
                  ),
            ),
            ...newPackages.map(
              (BulkEditablePackage p) =>
                  _servicesRepository.createServicePackage(
                    servicePackage: ServicesPackage(
                      id: p.id,
                      name: p.name.trim(),
                      description: p.description.trim(),
                      duration: p.duration,
                      price: p.price,
                      services: p.services,
                      orderCount: 0,
                    ),
                    image: p.image,
                  ),
            ),
            ...changedPackages.map(
              (BulkEditablePackage servicesPackage) =>
                  _servicesRepository.updateServicesPackage(
                    servicesPackageId: servicesPackage.id,
                    name: servicesPackage.name.trim(),
                    description: servicesPackage.description.trim(),
                    duration: servicesPackage.duration,
                    price: servicesPackage.price,
                    isActive: servicesPackage.isActive,
                    newServicesIds: servicesPackage.didServicesChange
                        ? servicesPackage.selectedServicesIds
                        : null,
                    image: servicesPackage.image,
                  ),
            ),
          ];

      final List<Either<ApiException, dynamic>> results = await Future.wait(
        operations,
      );

      final List<String> errors = <String>[];
      final List<Service> createdServices = <Service>[];
      int resultIndex = 0;

      for (final BulkEditableService service in newServices) {
        results[resultIndex++].fold(
          (ApiException error) => errors.add(error.message),
          (dynamic value) {
            if (value is Service) {
              _replaceServiceDraft(
                serviceDrafts,
                service.id,
                _persistedServiceDraft(service, value),
              );
              createdServices.add(value);
            }
          },
        );
      }

      for (final BulkEditableService service in changedServices) {
        results[resultIndex++].fold(
          (ApiException error) => errors.add(error.message),
          (dynamic value) {
            if (value is Service) {
              _replaceServiceDraft(
                serviceDrafts,
                service.id,
                _persistedServiceDraft(service, value),
              );
            }
          },
        );
      }

      for (final BulkEditablePackage servicesPackage in newPackages) {
        results[resultIndex++].fold(
          (ApiException error) => errors.add(error.message),
          (dynamic value) {
            if (value is ServicesPackage) {
              _replacePackageDraft(
                packageDrafts,
                servicesPackage.id,
                _persistedPackageDraft(servicesPackage, value),
              );
            }
          },
        );
      }

      for (final BulkEditablePackage servicesPackage in changedPackages) {
        results[resultIndex++].fold(
          (ApiException error) => errors.add(error.message),
          (dynamic value) {
            if (value is ServicesPackage) {
              _replacePackageDraft(
                packageDrafts,
                servicesPackage.id,
                _persistedPackageDraft(servicesPackage, value),
              );
            }
          },
        );
      }

      if (errors.isNotEmpty) {
        emit(
          state.copyWith(
            serviceDrafts: serviceDrafts,
            packageDrafts: packageDrafts,
            requestStatus: RequestStatus.failure,
            errorMessage: errors.first,
          ),
        );
        return Left<String, void>(errors.first);
      }

      emit(
        state.copyWith(
          serviceDrafts: serviceDrafts,
          packageDrafts: packageDrafts,
          requestStatus: RequestStatus.success,
          errorMessage: null,
        ),
      );

      // If services were created, update setup and other modules similar
      // to the behavior in `ServiceEditingView`'s callback.
      if (createdServices.isNotEmpty) {
        final AppServices? appServices = GetIt.I.getSafe<AppServices>();
        if (appServices != null &&
            appServices.isAbleToCompleteSetupProcess &&
            !(appServices.salon?.hasServices ?? false)) {
          final List<String> currentIds =
              appServices.salon?.services ?? <String>[];
          final List<String> newIds = createdServices
              .map((Service s) => s.id)
              .where((String id) => !currentIds.contains(id))
              .toList();

          if (newIds.isNotEmpty) {
            appServices
              ..updateSalon(
                GetIt.I<AppServices>().salon!.copyWith(
                  services: <String>[...currentIds, ...newIds],
                ),
              )
              ..updateSetupProgress(isServicesCompleted: true);
          }
        }
      }

      // Mark relevant areas as stale so other screens refresh.
      final List<StaleKey> keys = <StaleKey>[];
      if (newServices.isNotEmpty) {
        keys.add(StaleKey.services);
      }
      if (newPackages.isNotEmpty) {
        keys.add(StaleKey.packages);
      }
      if (keys.isNotEmpty) {
        keys.addAll(<StaleKey>[StaleKey.home, StaleKey.reservationManagement]);
        GetIt.I<RefreshManager>().markMultipleStale(keys);
      }

      return const Right<String, void>(null);
    } catch (_) {
      final String fallbackMessage = LocaleKeys.something_went_wrong.tr();
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          errorMessage: fallbackMessage,
        ),
      );
      return Left<String, void>(fallbackMessage);
    }
  }

  /// helpers for editing drafts from outside
  void updateServiceDraft(
    int index, {
    String? name,
    String? description,
    Duration? duration,
    double? price,
    bool? isActive,
    MultipartFile? image,
  }) {
    final List<BulkEditableService>? currentDrafts = state.serviceDrafts;
    if (currentDrafts == null || index < 0 || index >= currentDrafts.length) {
      return;
    }
    final List<BulkEditableService> drafts = List<BulkEditableService>.from(
      currentDrafts,
    );

    drafts[index] = drafts[index].copyWith(
      name: name,
      description: _truncateDescription(description),
      duration: duration,
      price: price,
      isActive: isActive,
      image: image,
    );
    emit(state.copyWith(serviceDrafts: drafts));
  }

  void removeServiceDraft(int index) {
    final List<BulkEditableService>? currentDrafts = state.serviceDrafts;
    if (currentDrafts == null || index < 0 || index >= currentDrafts.length) {
      return;
    }
    final List<BulkEditableService> drafts = List<BulkEditableService>.from(
      currentDrafts,
    )..removeAt(index);
    emit(state.copyWith(serviceDrafts: drafts));
  }

  void updatePackageDraft(
    int index, {
    String? name,
    String? description,
    Duration? duration,
    double? price,
    List<Service>? services,
    bool? isActive,
    MultipartFile? image,
  }) {
    final List<BulkEditablePackage>? currentDrafts = state.packageDrafts;
    if (currentDrafts == null || index < 0 || index >= currentDrafts.length) {
      return;
    }
    final List<BulkEditablePackage> drafts = List<BulkEditablePackage>.from(
      currentDrafts,
    );

    drafts[index] = drafts[index].copyWith(
      name: name,
      description: _truncateDescription(description),
      duration: duration,
      price: price,
      services: services,
      isActive: isActive,
      image: image,
    );
    emit(state.copyWith(packageDrafts: drafts));
  }

  static String? _truncateDescription(String? description) {
    if (description == null || description.length <= 255) {
      return description;
    }

    return description.substring(0, 255);
  }

  static BulkEditableService _persistedServiceDraft(
    BulkEditableService draft,
    Service persistedService,
  ) {
    final String trimmedDescription = draft.description.trim();

    return BulkEditableService.fromService(
      persistedService.copyWith(
        name: draft.name.trim(),
        description: trimmedDescription.isEmpty ? null : trimmedDescription,
        duration: draft.duration,
        price: draft.price,
        isActive: draft.isActive,
      ),
    );
  }

  static BulkEditablePackage _persistedPackageDraft(
    BulkEditablePackage draft,
    ServicesPackage persistedPackage,
  ) {
    final String trimmedDescription = draft.description.trim();

    return BulkEditablePackage.fromPackage(
      persistedPackage.copyWith(
        name: draft.name.trim(),
        description: trimmedDescription.isEmpty ? null : trimmedDescription,
        duration: draft.duration,
        price: draft.price,
        services: draft.services,
        isActive: draft.isActive,
      ),
    );
  }

  static void _replaceServiceDraft(
    List<BulkEditableService> drafts,
    String draftId,
    BulkEditableService replacement,
  ) {
    final int index = drafts.indexWhere(
      (BulkEditableService draft) => draft.id == draftId,
    );
    if (index != -1) {
      drafts[index] = replacement;
    }
  }

  static void _replacePackageDraft(
    List<BulkEditablePackage> drafts,
    String draftId,
    BulkEditablePackage replacement,
  ) {
    final int index = drafts.indexWhere(
      (BulkEditablePackage draft) => draft.id == draftId,
    );
    if (index != -1) {
      drafts[index] = replacement;
    }
  }

  @override
  Future<void> close() {
    logger.i('Closing ServicesBulkEditingCubit');
    // no resources to dispose
    return super.close();
  }
}
