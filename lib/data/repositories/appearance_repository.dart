import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/global.dart';

class AppearanceRepository {
  AppearanceRepository();

  ApiBaseHelper get _api => GetIt.I<ApiBaseHelper>();

  Future<Either<ApiException, AppearanceSettings>>
  getAppearanceSettings() async {
    try {
      final Response<dynamic> response = await _api.get(
        endpoint: Endpoints.salonAttributes,
      );

      final List<dynamic> attributesJson =
          (response.data['attributes'] as List<dynamic>?) ?? <dynamic>[];

      final List<SalonAttribute> attributes = attributesJson
          .map((json) => SalonAttribute.fromJson(json as Map<String, dynamic>))
          .toList();

      final AppearanceSettings settings = AppearanceSettings.fromAttributes(
        attributes,
      );

      return Right<ApiException, AppearanceSettings>(settings);
    } on ApiException catch (e) {
      logger.e('Error getting appearance settings', error: e);
      return Left<ApiException, AppearanceSettings>(e);
    } catch (e, s) {
      logger.e(
        'Unexpected error getting appearance settings',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, AppearanceSettings>(
        UnknownException(message: e.toString()),
      );
    }
  }

  Future<Either<ApiException, AppearanceSettings>> replaceAppearanceSettings({
    required List<SalonAttribute> attributes,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'attributes': attributes
            .map((SalonAttribute attr) => attr.toRequestJson())
            .toList(),
      };

      final Response<dynamic> response = await _api.put(
        endpoint: Endpoints.salonAttributes,
        body: body,
      );

      // Parse the response to return updated settings
      final List<dynamic> attributesJson =
          (response.data['attributes'] as List<dynamic>?) ?? <dynamic>[];

      final List<SalonAttribute> updatedAttributes = attributesJson
          .map((json) => SalonAttribute.fromJson(json as Map<String, dynamic>))
          .toList();

      final AppearanceSettings settings = AppearanceSettings.fromAttributes(
        updatedAttributes,
      );

      return Right<ApiException, AppearanceSettings>(settings);
    } on ApiException catch (e) {
      logger.e('Error replacing appearance settings', error: e);
      return Left<ApiException, AppearanceSettings>(e);
    } catch (e, s) {
      logger.e(
        'Unexpected error replacing appearance settings',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, AppearanceSettings>(
        UnknownException(message: e.toString()),
      );
    }
  }

  Future<Either<ApiException, List<SalonAttribute>>> uploadAttributeImages({
    PlatformFile? logo,
    List<PlatformFile>? galleryImages,
  }) async {
    try {
      if (logo == null && (galleryImages == null || galleryImages.isEmpty)) {
        return const Right<ApiException, List<SalonAttribute>>(
          <SalonAttribute>[],
        );
      }

      final Map<String, dynamic> formFields = <String, dynamic>{};
      int index = 0;

      // Add logo if provided
      if (logo != null) {
        final MultipartFile logoFile = await logo.createMultipartFile();
        formFields['attributes[$index][attribute_name]'] =
            SalonAttribute.logoKey;
        formFields['attributes[$index][attribute_image]'] = logoFile;
        index++;
      }

      // Add gallery images if provided
      if (galleryImages != null) {
        for (final PlatformFile galleryImage in galleryImages) {
          final MultipartFile galleryFile = await galleryImage
              .createMultipartFile();
          formFields['attributes[$index][attribute_name]'] =
              SalonAttribute.galleryKey;
          formFields['attributes[$index][attribute_image]'] = galleryFile;
          index++;
        }
      }

      final FormData formData = FormData.fromMap(formFields);

      final Response<dynamic> response = await _api.post(
        endpoint: Endpoints.salonAttributesImages,
        body: formData,
      );

      // Parse the response to get the created attributes
      final List<dynamic> attributesJson =
          (response.data['attributes'] as List<dynamic>?) ?? <dynamic>[];

      final List<SalonAttribute> createdAttributes = attributesJson
          .map((json) => SalonAttribute.fromJson(json as Map<String, dynamic>))
          .toList();

      return Right<ApiException, List<SalonAttribute>>(createdAttributes);
    } on ApiException catch (e) {
      logger.e('Error uploading attribute images', error: e);
      return Left<ApiException, List<SalonAttribute>>(e);
    } catch (e, s) {
      logger.e(
        'Unexpected error uploading attribute images',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, List<SalonAttribute>>(
        UnknownException(message: e.toString()),
      );
    }
  }

  Future<Either<ApiException, bool>> deleteAttributes({
    required List<String> ids,
  }) async {
    try {
      if (ids.isEmpty) {
        return const Right<ApiException, bool>(true);
      }

      final Map<String, dynamic> body = <String, dynamic>{'ids': ids};

      await _api.delete(endpoint: Endpoints.salonAttributes, body: body);

      return const Right<ApiException, bool>(true);
    } on ApiException catch (e) {
      logger.e('Error deleting attributes', error: e);
      return Left<ApiException, bool>(e);
    } catch (e, s) {
      logger.e('Unexpected error deleting attributes', error: e, stackTrace: s);
      return Left<ApiException, bool>(UnknownException(message: e.toString()));
    }
  }

  Future<Either<ApiException, void>> updateSalonAttribute({
    SalonAttribute? attribute,
  }) async {
    try {
      if (attribute == null) {
        return const Right<ApiException, void>(null);
      }

      final Map<String, dynamic> body = attribute.toJson();

      await _api.patch(
        endpoint: Endpoints.salonAttributes,
        body: <String, List<Map<String, dynamic>>>{
          'attributes': <Map<String, dynamic>>[body],
        },
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (e) {
      logger.e('Error updating salon attribute', error: e);

      return Left<ApiException, void>(e);
    } catch (e, s) {
      logger.e(
        'Unexpected error updating salon attribute',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, void>(UnknownException(message: e.toString()));
    }
  }

  Future<Either<ApiException, SalonAttribute>> createSalonAttribute({
    required String name,
    required String value,
  }) async {
    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'attributes': <Map<String, dynamic>>[
          <String, dynamic>{'attribute_name': name, 'attribute_value': value},
        ],
      };

      final Response<dynamic> response = await _api.post(endpoint: Endpoints.salonAttributes, body: body);

      final List<dynamic> attributesJson =
          (response.data['attributes'] as List<dynamic>?) ?? <dynamic>[];

      final List<SalonAttribute> createdAttributes = attributesJson
          .map((json) => SalonAttribute.fromJson(json as Map<String, dynamic>))
          .toList();

      return Right<ApiException, SalonAttribute>(createdAttributes.first);
    } on ApiException catch (e) {
      logger.e('Error creating salon attribute', error: e);

      return Left<ApiException, SalonAttribute>(e);
    } catch (e, s) {
      logger.e(
        'Unexpected error creating salon attribute',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, SalonAttribute>(UnknownException(message: e.toString()));
    }
  }
}
