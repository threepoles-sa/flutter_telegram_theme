import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'services_bulk_editing_state.dart';

class BulkEditableService extends Equatable {
  final Service original;
  final String name;
  final double price;
  final bool isActive;

  const BulkEditableService({
    required this.original,
    required this.name,
    required this.price,
    required this.isActive,
  });

  factory BulkEditableService.fromService(Service service) =>
      BulkEditableService(
        original: service,
        name: service.name,
        price: service.price,
        isActive: service.isActive,
      );

  String get id => original.id;

  bool get isChanged =>
      name.trim() != original.name.trim() ||
      price != original.price ||
      isActive != original.isActive;

  BulkEditableService copyWith({String? name, double? price, bool? isActive}) =>
      BulkEditableService(
        original: original,
        name: name ?? this.name,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
      );

  @override
  List<Object?> get props => <Object?>[original, name, price, isActive];
}

class BulkEditablePackage extends Equatable {
  final ServicesPackage original;
  final String name;
  final double price;
  final List<Service> services;
  final bool isActive;

  const BulkEditablePackage({
    required this.original,
    required this.name,
    required this.price,
    required this.services,
    required this.isActive,
  });

  factory BulkEditablePackage.fromPackage(ServicesPackage servicesPackage) =>
      BulkEditablePackage(
        original: servicesPackage,
        name: servicesPackage.name,
        price: servicesPackage.price,
        services: servicesPackage.services,
        isActive: servicesPackage.isActive,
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
      name.trim() != original.name.trim() ||
      price != original.price ||
      didServicesChange ||
      isActive != original.isActive;

  BulkEditablePackage copyWith({
    String? name,
    double? price,
    List<Service>? services,
    bool? isActive,
  }) => BulkEditablePackage(
    original: original,
    name: name ?? this.name,
    price: price ?? this.price,
    services: services ?? this.services,
    isActive: isActive ?? this.isActive,
  );

  @override
  List<Object?> get props => <Object?>[
    original,
    name,
    price,
    services,
    isActive,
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
  }) async {
    if (initialServices != null || initialPackages != null) {
      emit(
        state.copyWith(
          serviceDrafts: initialServices
              ?.map(BulkEditableService.fromService)
              .toList(),
          packageDrafts: initialPackages
              ?.map(BulkEditablePackage.fromPackage)
              .toList(),
        ),
      );
    }

    // fetch from repository if none provided
    try {
      final List<Service> services = <Service>[];
      final List<ServicesPackage> packages = <ServicesPackage>[];
      final userPreferences =
          GetIt.I<UserSettingsCubit>().state.userPreferences;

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
          serviceDrafts: services.map(BulkEditableService.fromService).toList(),
          packageDrafts: packages.map(BulkEditablePackage.fromPackage).toList(),
        ),
      );

      logger.i(
        'Services and packages loaded for bulk editing. Services loaded: ${state.serviceDrafts.length}, Packages loaded: ${state.packageDrafts.length}',
      );
    } catch (e) {
      // ignore errors; view can show empty list
    }
  }

  Future<Either<String, void>> submitBulkChanges() async {
    final List<BulkEditableService> changedServices = state.serviceDrafts
        .where((BulkEditableService service) => service.isChanged)
        .toList();
    final List<BulkEditablePackage> changedPackages = state.packageDrafts
        .where(
          (BulkEditablePackage servicesPackage) => servicesPackage.isChanged,
        )
        .toList();
    emit(
      state.copyWith(requestStatus: RequestStatus.loading, errorMessage: null),
    );

    try {
      final List<Future<Either<ApiException, dynamic>>> operations =
          <Future<Either<ApiException, dynamic>>>[
            ...changedServices.map(
              (BulkEditableService service) =>
                  _servicesRepository.updateService(
                    serviceId: service.id,
                    name: service.name.trim(),
                    price: service.price,
                    isActive: service.isActive,
                  ),
            ),
            ...changedPackages.map(
              (BulkEditablePackage servicesPackage) =>
                  _servicesRepository.updateServicesPackage(
                    servicesPackageId: servicesPackage.id,
                    name: servicesPackage.name.trim(),
                    price: servicesPackage.price,
                    isActive: servicesPackage.isActive,
                    newServicesIds: servicesPackage.didServicesChange
                        ? servicesPackage.selectedServicesIds
                        : null,
                  ),
            ),
          ];

      final List<Either<ApiException, dynamic>> results = await Future.wait(
        operations,
      );

      final List<String> errors = <String>[];
      for (final Either<ApiException, dynamic> result in results) {
        result.fold(
          (ApiException error) => errors.add(error.message),
          (_) => null,
        );
      }

      if (errors.isNotEmpty) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: errors.first,
          ),
        );
        return Left<String, void>(errors.first);
      }

      emit(
        state.copyWith(
          requestStatus: RequestStatus.success,
          errorMessage: null,
        ),
      );
      return const Right<String, void>(null);
    } catch (_) {
      const String fallbackMessage = 'Something went wrong';
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          errorMessage: fallbackMessage,
        ),
      );
      return const Left<String, void>(fallbackMessage);
    }
  }

  /// helpers for editing drafts from outside
  void updateServiceDraft(
    int index, {
    String? name,
    double? price,
    bool? isActive,
  }) {
    final List<BulkEditableService> drafts = List.from(state.serviceDrafts);
    drafts[index] = drafts[index].copyWith(
      name: name,
      price: price,
      isActive: isActive,
    );
    emit(state.copyWith(serviceDrafts: drafts));
  }

  void updatePackageDraft(
    int index, {
    String? name,
    double? price,
    List<Service>? services,
    bool? isActive,
  }) {
    final List<BulkEditablePackage> drafts = List.from(state.packageDrafts);
    drafts[index] = drafts[index].copyWith(
      name: name,
      price: price,
      services: services,
      isActive: isActive,
    );
    emit(state.copyWith(packageDrafts: drafts));
  }

  @override
  Future<void> close() {
    logger.i('Closing ServicesBulkEditingCubit');
    // no resources to dispose
    return super.close();
  }
}
