import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

class LocalReservationDataSource {
  Future<Either<ApiException, QueryList<Reservation>>>
  getCachedReservations() async {
    try {
      final Box<QueryList<dynamic>> reservationsBox =
          await Hive.openBox<QueryList<dynamic>>(
            AppStrings.reservationsBoxName,
          );

      final QueryList<dynamic>? cachedData = reservationsBox.get(
        AppStrings.currentReservationsKey,
      );
      final QueryList<Reservation> cachedReservations = QueryList<Reservation>(
        data:
            cachedData?.data.map((e) => e as Reservation).toList() ??
            <Reservation>[],
        currentPage: cachedData?.currentPage ?? 0,
        lastPage: cachedData?.lastPage ?? 0,
      );

      return Right<ApiException, QueryList<Reservation>>(cachedReservations);
    } catch (error) {
      return Left<ApiException, QueryList<Reservation>>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<bool> cacheReservations(
    QueryList<Reservation> reservations, {
    bool isHaveFilter = false,
  }) async {
    try {
      if (isHaveFilter) {
        return true;
      }

      final Box<QueryList<Reservation>> reservationsBox =
          await Hive.openBox<QueryList<Reservation>>(
            AppStrings.reservationsBoxName,
          );

      await reservationsBox.put(
        AppStrings.currentReservationsKey,
        reservations,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, QueryList<Client>>> getCachedClients() async {
    try {
      final Box<Client> clientsBox = await Hive.openBox<Client>(
        AppStrings.clientsBoxName,
      );

      final List<Client> cachedClients = clientsBox.values
          .whereType<Client>()
          .map((Client element) => element)
          .toList();

      return Right<ApiException, QueryList<Client>>(
        QueryList<Client>(
          data: cachedClients,
          currentPage: cachedClients.isEmpty ? 0 : 1,
          lastPage: cachedClients.isEmpty ? 0 : 1,
        ),
      );
    } catch (error) {
      return Left<ApiException, QueryList<Client>>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<bool> cacheClients(List<Client> clients) async {
    try {
      final Box<Client> clientsBox = await Hive.openBox<Client>(
        AppStrings.clientsBoxName,
      );
      await clientsBox.putAll(<dynamic, Client>{
        for (Client v in clients) v.id: v,
      });

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, Reservation>> getCachedReservation(
    String reservationId,
  ) async {
    try {
      final Either<ApiException, QueryList<Reservation>>
      cachedReservationsResult = await getCachedReservations();

      return cachedReservationsResult.fold(
        (ApiException error) => Left<ApiException, Reservation>(error),
        (QueryList<Reservation> reservations) {
          try {
            final Reservation? reservation = reservations.data
                .where((Reservation r) => r.id == reservationId)
                .firstOrNull;
            if (reservation == null) {
              throw NotFoundException(
                message: LocaleKeys.there_is_no_internet_connection.tr(),
                url: '${Endpoints.orders}/$reservationId',
              );
            }
            return Right<ApiException, Reservation>(reservation);
          } catch (error) {
            return Left<ApiException, Reservation>(
              NotFoundException(
                message: LocaleKeys.there_is_no_internet_connection.tr(),
                url: '${Endpoints.orders}/$reservationId',
              ),
            );
          }
        },
      );
    } catch (error) {
      return Left<ApiException, Reservation>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<Either<ApiException, Client>> getCachedClient(
    String phoneNumber,
  ) async {
    try {
      final Either<ApiException, QueryList<Client>> cachedClientsResult =
          await getCachedClients();

      return cachedClientsResult.fold(
        (ApiException error) => Left<ApiException, Client>(error),
        (QueryList<Client> clients) {
          try {
            final Client? client = clients.data
                .where((Client c) => c.phoneNumber == phoneNumber)
                .firstOrNull;

            if (client == null) {
              throw NotFoundException(
                message: LocaleKeys.there_is_no_internet_connection.tr(),
                url: Endpoints.customers,
              );
            }

            return Right<ApiException, Client>(client);
          } catch (error) {
            return Left<ApiException, Client>(
              NotFoundException(
                message: LocaleKeys.there_is_no_internet_connection.tr(),
                url: Endpoints.customers,
              ),
            );
          }
        },
      );
    } catch (error) {
      return Left<ApiException, Client>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }
}
