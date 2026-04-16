import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dart:convert';
import 'package:hive_ce_flutter/hive_flutter.dart'; // needed only for migration/cleanup
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/data_sources/local_salon_data_source.dart';
import 'package:salon_template/data/data_sources/local_services_data_source.dart';
import 'package:salon_template/data/data_sources/local_user_data_source.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';
import 'package:three_poles_core_app/global.dart';

class EnvOverrideState {
  const EnvOverrideState({
    this.removeSubscriptions = false,
    this.removeServices = false,
    this.removePackages = false,
    this.removeWorkingHours = false,
    this.removeSpecialists = false,
  });

  final bool removeSubscriptions;
  final bool removeServices;
  final bool removePackages;
  final bool removeWorkingHours;
  final bool removeSpecialists; // hides team except owner

  bool get hasOverrides =>
      removeSubscriptions ||
      removeServices ||
      removePackages ||
      removeWorkingHours ||
      removeSpecialists;

  EnvOverrideState copyWith({
    bool? removeSubscriptions,
    bool? removeServices,
    bool? removePackages,
    bool? removeWorkingHours,
    bool? removeSpecialists,
  }) => EnvOverrideState(
    removeSubscriptions: removeSubscriptions ?? this.removeSubscriptions,
    removeServices: removeServices ?? this.removeServices,
    removePackages: removePackages ?? this.removePackages,
    removeWorkingHours: removeWorkingHours ?? this.removeWorkingHours,
    removeSpecialists: removeSpecialists ?? this.removeSpecialists,
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'removeSubscriptions': removeSubscriptions,
    'removeServices': removeServices,
    'removePackages': removePackages,
    'removeWorkingHours': removeWorkingHours,
    'removeSpecialists': removeSpecialists,
  };

  factory EnvOverrideState.fromMap(Map<String, dynamic>? map) =>
      EnvOverrideState(
        removeSubscriptions: map?['removeSubscriptions'] == true,
        removeServices: map?['removeServices'] == true,
        removePackages: map?['removePackages'] == true,
        removeWorkingHours: map?['removeWorkingHours'] == true,
        removeSpecialists: map?['removeSpecialists'] == true,
      );
}

class EnvManagementService {
  EnvManagementService._();

  static final EnvManagementService instance = EnvManagementService._();

  static const String _stateKey = 'env_management_state';

  final LocalUserDataSource _localUserDataSource = LocalUserDataSource();
  final LocalSalonDataSource _localSalonDataSource = LocalSalonDataSource();
  final LocalServicesDataSource _localServicesDataSource =
      LocalServicesDataSource();

  Flavor _mainFlavor = Flavor.dev;
  Flavor _currentFlavor = Flavor.dev;
  EnvOverrideState _overrides = const EnvOverrideState();
  bool _isInitialized = false;

  Flavor get configuredMainFlavor => _mainFlavor;
  Flavor get currentFlavor => _currentFlavor;
  EnvOverrideState get overrides => _overrides;
  bool get isEnabledForBuild => _mainFlavor != Flavor.production;

  Future<void> initialize({required Flavor mainFlavor}) async {
    _mainFlavor = mainFlavor;

    // Attempt to load JSON string from SharedPreferences; migrate from Hive if
    // the prefs entry isn't present but old hive data exists.
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedJson = prefs.getString(_stateKey);
    logger.i('Loaded environment management state json: $savedJson');
    if (savedJson != null) {
      try {
        final Map<String, dynamic> state = Map<String, dynamic>.from(
          jsonDecode(savedJson) as Map,
        );
        _currentFlavor =
            _parseFlavor(state['currentFlavor']?.toString()) ?? _mainFlavor;
        _overrides = EnvOverrideState.fromMap(state['overrides']);
      } catch (e, s) {
        logger.w(
          'Failed to parse env state JSON, clearing prefs',
          error: e,
          stackTrace: s,
        );
        await prefs.remove(_stateKey);
        _currentFlavor = _mainFlavor;
        _overrides = const EnvOverrideState();
        await _saveState();
      }
    } else {
      // No pref yet; try migrating from hive for existing installations.
      if (Hive.isBoxOpen(AppStrings.envManagementBoxName) ||
          await Hive.boxExists(AppStrings.envManagementBoxName)) {
        try {
          final Box<dynamic> box = await Hive.openBox<dynamic>(
            AppStrings.envManagementBoxName,
          );
          final dynamic hiveState = box.get(_stateKey);
          if (hiveState is Map) {
            final Map<String, dynamic> state = Map<String, dynamic>.from(
              hiveState,
            );
            _currentFlavor =
                _parseFlavor(state['currentFlavor']?.toString()) ?? _mainFlavor;
            _overrides = EnvOverrideState.fromMap(state['overrides']);
            logger.i('Migrated env state from Hive to SharedPreferences');
          }
          await box.close();
          await Hive.deleteBoxFromDisk(AppStrings.envManagementBoxName);
        } catch (_) {}
      }

      // If migration didn't populate values, use defaults and save.
      // (_currentFlavor and _overrides are non-nullable, so nothing to check.)
      await _saveState();
    }

    flavor = _currentFlavor;
    _isInitialized = true;
  }

  Color colorForFlavor(Flavor value) {
    switch (value) {
      case Flavor.dev:
        return const Color(0xFF0B8B6B);
      case Flavor.staging:
        return const Color(0xFFB56A00);
      case Flavor.production:
        return const Color(0xFFB42318);
    }
  }

  String get currentFlavorLabel => currentFlavor.name.toUpperCase();

  Future<void> updateOverrides(
    EnvOverrideState nextState, {
    bool syncRuntime = false,
  }) async {
    _overrides = nextState;
    await _saveState();
    if (syncRuntime) {
      await syncRuntimeState();
    }
  }

  Future<void> changeFlavor(Flavor nextFlavor) async {
    if (!isEnabledForBuild || nextFlavor == _currentFlavor) {
      return;
    }

    _currentFlavor = nextFlavor;
    flavor = nextFlavor;

    await _saveState();
    await _restartApp();
  }

  User applyUser(User user) => user;

  List<User> applyUsers(List<User> users) {
    if (!_overrides.removeSpecialists) {
      return users;
    }

    final String? ownerId = GetIt.I.isRegistered<AppServices>()
        ? GetIt.I<AppServices>().user?.id
        : null;
    if (ownerId == null || ownerId.isEmpty) {
      return const <User>[];
    }

    return users.where((User user) => user.id == ownerId).toList();
  }

  Salon applySalon(Salon salon) {
    Salon updatedSalon = salon;

    if (_overrides.removeSubscriptions) {
      updatedSalon = updatedSalon.copyWith(subscription: null);
    }
    if (_overrides.removeServices) {
      updatedSalon = updatedSalon.copyWith(services: <String>[]);
    }
    if (_overrides.removePackages) {
      updatedSalon = updatedSalon.copyWith(servicesPackages: <String>[]);
    }
    if (_overrides.removeWorkingHours) {
      updatedSalon = updatedSalon.copyWith(weekDays: <WeekDay>[]);
    }
    if (_overrides.removeSpecialists) {
      // preserve owner user only
      final String? ownerId = GetIt.I.isRegistered<AppServices>()
          ? GetIt.I<AppServices>().user?.id
          : null;
      if (ownerId != null && ownerId.isNotEmpty) {
        updatedSalon = updatedSalon.copyWith(
          specialists: updatedSalon.specialists
              .where((id) => id == ownerId)
              .toList(),
          users: updatedSalon.users
              ?.where((User user) => user.id == ownerId)
              .toList(),
        );
      } else {
        updatedSalon = updatedSalon.copyWith(
          specialists: <String>[],
          users: updatedSalon.users == null ? null : <User>[],
        );
      }
    }

    return updatedSalon;
  }

  Organization applyOrganization(Organization organization) =>
      organization.copyWith(
        subscription: _overrides.removeSubscriptions
            ? null
            : organization.subscription,
        salons: organization.salons.map(applySalon).toList(),
      );

  List<Organization> applyOrganizations(List<Organization> organizations) =>
      organizations.map(applyOrganization).toList();

  List<Service> applyServices(List<Service> services) =>
      _overrides.removeServices ? const <Service>[] : services;

  List<ServicesPackage> applyPackages(List<ServicesPackage> packages) =>
      _overrides.removePackages ? const <ServicesPackage>[] : packages;

  List<WeekDay> applyWorkingHours(List<WeekDay> weekDays) =>
      _overrides.removeWorkingHours ? const <WeekDay>[] : weekDays;

  Subscription? applyCurrentSubscription(Subscription? subscription) =>
      _overrides.removeSubscriptions ? null : subscription;

  SubscriptionHistory applySubscriptionHistory(SubscriptionHistory history) =>
      _overrides.removeSubscriptions
      ? const SubscriptionHistory(
          items: <Subscription>[],
          page: 1,
          pageSize: 5,
          totalPages: 1,
          total: 0,
        )
      : history;

  Future<void> syncRuntimeState() async {
    AppServices? appServices;
    if (GetIt.I.isRegistered<AppServices>()) {
      appServices = GetIt.I<AppServices>();
      try {
        await appServices.requestCurrentUser();
      } catch (_) {}

      final User? currentUser = appServices.user;
      final Salon? currentSalon = appServices.salon;
      if (currentUser != null) {
        final User updatedUser = applyUser(currentUser);
        await appServices.setUser(updatedUser);
        if (currentSalon != null) {
          final Salon updatedSalon = applySalon(currentSalon);
          await appServices.updateSalon(updatedSalon, updateSettings: false);
          await _localUserDataSource.cacheUserData(
            user: updatedUser,
            salon: updatedSalon,
          );
        } else {
          await _localUserDataSource.cacheUserData(user: updatedUser);
        }
      }
    }

    if (_overrides.removeServices) {
      await _localServicesDataSource.cacheServices(const <Service>[]);
    }
    if (_overrides.removePackages) {
      await _localServicesDataSource.cacheServicesPackages(
        const <ServicesPackage>[],
      );
    }
    if (_overrides.removeWorkingHours) {
      await _localSalonDataSource.cacheWorkingHours(const <WeekDay>[]);
    }
    if (_overrides.removeSpecialists) {
      // ensure local cache salons also have filtered list; rely on
      // syncRuntimeState's earlier updateSalon/cacheUserData call to handle
      // the salon object itself.
    }

    if (GetIt.I.isRegistered<ListsCubit>()) {
      final ListsCubit listsCubit = GetIt.I<ListsCubit>();
      final User? currentUser = appServices?.user;
      final Salon? currentSalon = appServices?.salon;
      if (currentUser != null) {
        listsCubit.updateUser(applyUser(currentUser));
      }
      if (currentSalon != null) {
        listsCubit.updateSalon(applySalon(currentSalon));
      }
    }
  }

  Future<void> _saveState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> map = <String, dynamic>{
      'currentFlavor': _currentFlavor.name,
      'overrides': _overrides.toMap(),
    };
    await prefs.setString(_stateKey, jsonEncode(map));
    logger.i(
      'Saved environment management state (prefs): $_currentFlavor with overrides: ${_overrides.toMap()}',
    );
  }

  Future<void> _restartApp() async {
    final Future<void> Function()? callback = restartApplication;
    if (callback != null) {
      await callback();
    }
  }

  Flavor? _parseFlavor(String? value) {
    for (final Flavor item in Flavor.values) {
      if (item.name == value) {
        return item;
      }
    }
    return null;
  }

  @override
  String toString() =>
      'EnvManagementService(mainFlavor: $_mainFlavor, currentFlavor: $_currentFlavor, overrides: ${_overrides.toMap()}, initialized: $_isInitialized)';
}
