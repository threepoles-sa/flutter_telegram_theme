import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/modules/reservation_website_management/models/salon_path_model.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

class SalonPathRepository extends AbstractRepository {
  SalonPathRepository({
    required super.apiBaseHelper,
    super.salonId,
    super.userId,
  });

  Future<Either<ApiException, SalonPath>> getCurrentPath() async {
    try {
      final Response response = await apiBaseHelper.get(
        endpoint: '${Endpoints.salonPath}/current',
      );
      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload = Map<String, dynamic>.from(
          response.data!,
        );
        final SalonPath parsed = SalonPath.fromResponse(payload);
        return Right<ApiException, SalonPath>(parsed);
      }

      return Left<ApiException, SalonPath>(
        UnknownException(
          message:
              response.data?['message']?.toString() ??
              'Failed to fetch salon path',
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      logger.w('ApiException when fetching salon path: $e');
      return Left<ApiException, SalonPath>(e);
    } catch (e, s) {
      logger.e('Unexpected error fetching salon path', error: e, stackTrace: s);
      return Left<ApiException, SalonPath>(
        UnknownException(message: e.toString(), url: Endpoints.salonPath),
      );
    }
  }

  Future<Either<ApiException, SalonPath>> getPreviousPath() async {
    try {
      final Response response = await apiBaseHelper.get(
        endpoint: '${Endpoints.salonPath}/info',
      );
      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload = Map<String, dynamic>.from(
          response.data!,
        );

        final String? previousPath = payload['data']?['previous_url']?['url']
            ?.toString();
        final String? previousPathDeactivatedAt =
            payload['data']?['next_change_at']?.toString();
        final DateTime? expiresAt = previousPathDeactivatedAt == null
            ? null
            : DateTimeUtils.parseServerDateTime(previousPathDeactivatedAt);

        final SalonPath parsed = SalonPath(
          current: '',
          previous: previousPath,
          previousExpiresAt: expiresAt,
          canChangePath: payload['data']?['can_change_now'] ?? true,
        );
        return Right<ApiException, SalonPath>(parsed);
      }

      return Left<ApiException, SalonPath>(
        UnknownException(
          message:
              response.data?['message']?.toString() ??
              'Failed to fetch salon path',
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      logger.w('ApiException when fetching salon path: $e');
      return Left<ApiException, SalonPath>(e);
    } catch (e, s) {
      logger.e('Unexpected error fetching salon path', error: e, stackTrace: s);
      return Left<ApiException, SalonPath>(
        UnknownException(message: e.toString(), url: Endpoints.salonPath),
      );
    }
  }

  Future<Either<ApiException, bool>> checkAvailability(String candidate) async {
    try {
      final Response response = await apiBaseHelper.post(
        endpoint: Endpoints.salonPathCheck,
        body: <String, dynamic>{'path': candidate, 'slug': candidate},
      );

      if (response.isSuccessful && response.data != null) {
        final dynamic data = response.data!['data'] ?? response.data;
        if (data is bool) return Right<ApiException, bool>(data);
        if (data is Map<String, dynamic> && data['available'] != null) {
          return Right<ApiException, bool>(data['available'] == true);
        }
        if (response.data?['available'] != null) {
          return Right<ApiException, bool>(response.data!['available'] == true);
        }
      }

      return Left<ApiException, bool>(
        UnknownException(
          message:
              response.data?['message']?.toString() ??
              'Failed to check availability',
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      logger.w('ApiException when checking availability: $e');
      return Left<ApiException, bool>(e);
    } catch (e, s) {
      logger.e(
        'Unexpected error checking availability',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, bool>(
        UnknownException(message: e.toString(), url: Endpoints.salonPathCheck),
      );
    }
  }

  Future<Either<ApiException, SalonPath>> save(String newPath) async {
    try {
      final Response response = await apiBaseHelper.post(
        endpoint: Endpoints.salonPath,
        body: <String, dynamic>{'url': newPath},
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload = Map<String, dynamic>.from(
          response.data!,
        );
        final SalonPath parsed = SalonPath.fromResponse(payload);
        return Right<ApiException, SalonPath>(parsed);
      }

      return Left<ApiException, SalonPath>(
        UnknownException(
          message:
              response.data?['message']?.toString() ??
              'Failed to save salon path',
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      logger.w('ApiException when saving salon path: $e');
      return Left<ApiException, SalonPath>(e);
    } catch (e, s) {
      logger.e('Unexpected error saving salon path', error: e, stackTrace: s);
      return Left<ApiException, SalonPath>(
        UnknownException(message: e.toString(), url: Endpoints.salonPath),
      );
    }
  }
}
