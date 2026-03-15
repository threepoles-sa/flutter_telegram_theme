import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/global.dart';

class StorageRepository extends AbstractRepository {
  final String storageEndpoint = Endpoints.storage;
  final String uploadImage = '${Endpoints.storage}/upload';

  StorageRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Update salon image.
  /// - [image] is the image to be uploaded.
  ///
  Future<Either<ApiException, void>> updateSalonImage(File image) async {
    try {
      await apiBaseHelper.post(
        endpoint: uploadImage,
        body: FormData.fromMap(<String, dynamic>{
          'image': await _getMultiPartFile(image),
          'salon_id': salonId,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      logger.i(error);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: uploadImage),
      );
    }
  }

  /// Update commercial register file.
  /// - [file] is the file to be uploaded.
  ///
  Future<Either<ApiException, void>> updateCommercialRegisterFile(
    File file,
  ) async {
    try {
      await apiBaseHelper.post(
        endpoint: uploadImage,
        body: FormData.fromMap(<String, dynamic>{
          'image': await _getMultiPartFile(file),
          'salon_id': salonId,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      logger.i(error);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: uploadImage),
      );
    }
  }

  /// Update specialists image.
  /// - [image] is the image to be uploaded.
  /// - [specialistId] is the id of the specialist to be updated.
  ///
  Future<Either<ApiException, void>> updateSpecialistImage({
    required File image,
    String? specialistId,
  }) async {
    try {
      await apiBaseHelper.post(
        endpoint: uploadImage,
        body: FormData.fromMap(<String, dynamic>{
          'image': await _getMultiPartFile(image),
          'user_id': userId,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      logger.i(error);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: uploadImage),
      );
    }
  }

  /// Get [MultipartFile] from [File].
  /// - [file] is the file to be converted.
  /// Returns the [MultipartFile].
  Future<MultipartFile> _getMultiPartFile(File file) async =>
      MultipartFile.fromFile(
        file.path,
        filename: buildUniqueUploadFileName(
          file.uri.pathSegments.isNotEmpty
              ? file.uri.pathSegments.last
              : 'upload',
        ),
      );
}
