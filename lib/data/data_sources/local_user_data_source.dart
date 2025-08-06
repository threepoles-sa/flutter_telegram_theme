import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data.dart';

class LocalUserDataSource {
  Future<Either<ApiException, Tuple2<Salon, User>>> getCachedUserData() async {
    try {
      final Box<User> userBox =
          await Hive.openBox<User>(AppStrings.userBoxName);
      final Box<Salon> salonBox =
          await Hive.openBox<Salon>(AppStrings.salonBoxName);

      final User? cachedUser = userBox.get(AppStrings.currentUserKey);
      final Salon? cachedSalon = salonBox.get(AppStrings.currentSalonKey);

      if (cachedUser != null && cachedSalon != null) {
        return Right<ApiException, Tuple2<Salon, User>>(
          Tuple2<Salon, User>(cachedSalon, cachedUser),
        );
      } else {
        return Left<ApiException, Tuple2<Salon, User>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.users,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, Tuple2<Salon, User>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheUserData({
    required User user,
    required Salon salon,
  }) async {
    try {
      final Box<User> userBox =
          await Hive.openBox<User>(AppStrings.userBoxName);
      final Box<Salon> salonBox =
          await Hive.openBox<Salon>(AppStrings.salonBoxName);

      await Future.wait(<Future<void>>[
        userBox.put(AppStrings.currentUserKey, user),
        salonBox.put(AppStrings.currentSalonKey, salon),
      ]);

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<void> clearCachedUserData() async {
    try {
      final Box<User> userBox =
          await Hive.openBox<User>(AppStrings.userBoxName);
      final Box<Salon> salonBox =
          await Hive.openBox<Salon>(AppStrings.salonBoxName);

      await Future.wait(<Future<void>>[
        userBox.delete(AppStrings.currentUserKey),
        salonBox.delete(AppStrings.currentSalonKey),
      ]);
    } catch (_) {}
  }

  Future<bool> cacheUsers(List<User> users) async {
    try {
      final Box<User> usersBox =
          await Hive.openBox<User>(AppStrings.usersBoxName);
      await usersBox.clear();
      await usersBox.addAll(users);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> cacheFilteredUsers({
    required List<User> users,
    required List<String> statuses,
    required List<String> roles,
  }) async {
    try {
      final String cacheKey = _generateFilterCacheKey(statuses, roles);
      final Box<List<dynamic>> filteredUsersBox =
          await Hive.openBox<List<dynamic>>(
              '${AppStrings.usersBoxName}_filtered');

      await filteredUsersBox.put(cacheKey, users);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Either<ApiException, List<User>>> getCachedFilteredUsers({
    required List<String> statuses,
    required List<String> roles,
  }) async {
    try {
      final String cacheKey = _generateFilterCacheKey(statuses, roles);
      final Box<List<dynamic>> filteredUsersBox =
          await Hive.openBox<List<dynamic>>(
              '${AppStrings.usersBoxName}_filtered');

      final List<dynamic>? cachedData = filteredUsersBox.get(cacheKey);
      if (cachedData == null || cachedData.isEmpty) {
        return Left<ApiException, List<User>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }

      final List<User> usersData = cachedData.cast<User>();

      return Right<ApiException, List<User>>(usersData);
    } catch (e) {
      return Left<ApiException, List<User>>(
        UnknownException(
          message: e.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  String _generateFilterCacheKey(List<String> statuses, List<String> roles) {
    final List<String> sortedStatuses = List<String>.from(statuses)..sort();
    final List<String> sortedRoles = List<String>.from(roles)..sort();

    final String statusKey =
        sortedStatuses.isNotEmpty ? sortedStatuses.join('_') : 'all';
    final String roleKey =
        sortedRoles.isNotEmpty ? sortedRoles.join('_') : 'all';
    return 'filtered_${statusKey}_$roleKey';
  }

  /// Get cached users list.
  Future<Either<ApiException, List<User>>> getCachedUsers() async {
    try {
      final Box<User> usersBox =
          await Hive.openBox<User>(AppStrings.usersBoxName);
      final List<User> usersData = usersBox.values
          .whereType<User>()
          .map((User element) => element)
          .toList();

      if (usersData.isEmpty) {
        return Left<ApiException, List<User>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }

      return Right<ApiException, List<User>>(usersData);
    } catch (e) {
      return Left<ApiException, List<User>>(
        UnknownException(
          message: e.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<Either<ApiException, QueryList<Contract>>> getCachedContracts({
    required String userId,
  }) async {
    try {
      final Box<QueryList<dynamic>> contractsBox =
          await Hive.openBox<QueryList<dynamic>>(
        AppStrings.contractsBoxName,
      );

      final QueryList<dynamic>? cachedData =
          contractsBox.get(AppStrings.currentContractsKey(userId));
      final QueryList<Contract> cachedContracts = QueryList<Contract>(
        data:
            cachedData?.data.map((e) => e as Contract).toList() ?? <Contract>[],
        currentPage: cachedData?.currentPage ?? 0,
        lastPage: cachedData?.lastPage ?? 0,
      );
      return Right<ApiException, QueryList<Contract>>(cachedContracts);
    } catch (error) {
      return Left<ApiException, QueryList<Contract>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheContracts({
    required QueryList<Contract> contracts,
    required String userId,
    bool isHaveFilter = false,
  }) async {
    try {
      if (isHaveFilter) {
        return true;
      }

      final Box<QueryList<dynamic>> contractsBox =
          await Hive.openBox<QueryList<dynamic>>(
        AppStrings.contractsBoxName,
      );

      await contractsBox.put(
        AppStrings.currentContractsKey(userId),
        contracts,
      );
      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, QueryList<Incentive>>> getCachedIncentives({
    required String userId,
  }) async {
    try {
      final Box<QueryList<dynamic>> incentivesBox =
          await Hive.openBox<QueryList<dynamic>>(
        AppStrings.incentivesBoxName,
      );

      final QueryList<dynamic>? cachedData =
          incentivesBox.get(AppStrings.currentIncentivesKey(userId));
      final QueryList<Incentive> cachedIncentives = QueryList<Incentive>(
        data: cachedData?.data.map((e) => e as Incentive).toList() ??
            <Incentive>[],
        currentPage: cachedData?.currentPage ?? 0,
        lastPage: cachedData?.lastPage ?? 0,
      );
      return Right<ApiException, QueryList<Incentive>>(cachedIncentives);
    } catch (error) {
      return Left<ApiException, QueryList<Incentive>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheIncentives({
    required QueryList<Incentive> incentives,
    required String userId,
    bool isHaveFilter = false,
  }) async {
    try {
      if (isHaveFilter) {
        return true;
      }

      final Box<QueryList<dynamic>> incentivesBox =
          await Hive.openBox<QueryList<dynamic>>(
        AppStrings.incentivesBoxName,
      );

      await incentivesBox.put(
        AppStrings.currentIncentivesKey(userId),
        incentives,
      );
      return true;
    } catch (error) {
      return false;
    }
  }
}
