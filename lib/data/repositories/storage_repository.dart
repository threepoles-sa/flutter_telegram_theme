import 'dart:io';

import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/global.dart';

class StorageRepository extends AbstractRepository {
  final String storageEndpoint = Endpoints.storage;
  final String uploadImage = '${Endpoints.storage}/upload';

  StorageRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.specialistId,
    required super.isUserSpecialist,
  });

  /// Update salon image.
  /// - [image] is the image to be uploaded.
  ///
  Future<Either<ApiException, void>> updateSalonImage(
    File image,
  ) async {
    try {
      final Response<dynamic> response = await apiBaseHelper.post(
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
      final Response<dynamic> response = await apiBaseHelper.post(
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
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: uploadImage,
        body: FormData.fromMap(<String, dynamic>{
          'image': await _getMultiPartFile(image),
          'specialist_id': specialistId ?? this.specialistId,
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
        filename: file.path.split('/').last,
      );
}
