import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';

class CompleteAccountRepository {
  final UserRepository userRepository;

  CompleteAccountRepository({required this.userRepository});

  Future<Either<String, Tuple2<Salon, User>>> submit({
    String? salonName,
    PlaceGeometry? placeGeometry,
    PlatformFile? logo,
    PlatformFile? commercialRegister,
    String? password,
  }) async {
    try {
      MultipartFile? salonLogoFile;
      MultipartFile? commercialRegisterFile;

      await Future.wait(<Future<void>>[
        if (logo != null)
          logo.createMultipartFile().then(
            (MultipartFile f) => salonLogoFile = f,
          ),
        if (commercialRegister != null)
          commercialRegister.createMultipartFile().then(
            (MultipartFile f) => commercialRegisterFile = f,
          ),
      ]);

      final Map<String, dynamic> body = <String, dynamic>{
        if (salonName?.trim().isNotEmpty ?? false) 'name': salonName?.trim(),
        if (password?.isNotEmpty ?? false) 'password': password,
        if (placeGeometry != null)
          'location':
              '${placeGeometry.latitude},${placeGeometry.longitude},${placeGeometry.geohash},${placeGeometry.countryCode},${placeGeometry.cityCode},${placeGeometry.addressAr?.replaceAll(',', ' ')}',
        if (salonLogoFile != null) 'image': salonLogoFile,
        if (commercialRegisterFile != null)
          'commercial_register': commercialRegisterFile,
      };

      final ApiBaseHelper api = GetIt.I<ApiBaseHelper>();
      final Response<dynamic> response = await api.post(
        endpoint: Endpoints.completeAccount,
        body: FormData.fromMap(body),
      );

      if (!response.isSuccessful) {
        return Left(response.data?['message']?.toString() ?? LocaleKeys.error_happened.tr());
      }

      final Either<ApiException, Tuple2<Salon, User>> refreshed =
          await userRepository.getCurrentUser();
      return refreshed.fold((ApiException l) => Left(l.message), (
        Tuple2<Salon, User> data,
      ) async {
        final AppServices app = GetIt.I<AppServices>();
        await app.setUser(data.value2);
        await app.updateSalon(data.value1);
        return Right(data);
      });
    } on ApiException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
