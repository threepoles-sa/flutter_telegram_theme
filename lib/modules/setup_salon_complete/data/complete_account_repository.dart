import 'package:country_picker/country_picker.dart' as cp;
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:world_countries/world_countries.dart';

class CompleteAccountRepository {
  final UserRepository userRepository;

  CompleteAccountRepository({required this.userRepository});

  Future<Either<String, Tuple2<Salon, User>>> submit({
    required String name,
    String? salonName,
    PlaceGeometry? placeGeometry,
    PlatformFile? logo,
    PlatformFile? commercialRegister,
    String? referralCode,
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

      String currencyCode = _phoneCountryCurrency() ?? 'USD';

      final Map<String, dynamic> body = <String, dynamic>{
        'name': name.trim(),
        if (salonName?.trim().isNotEmpty ?? false) ...<String, dynamic>{
          'salon_name': salonName?.trim(),
        },
        'currency': currencyCode,
        if (referralCode?.trim().isNotEmpty ?? false)
          'referral_code': referralCode!.trim(),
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
        return Left(
          response.data?['message']?.toString() ??
              LocaleKeys.error_happened.tr(),
        );
      }

      final Either<ApiException, Tuple2<Salon?, User>> refreshed =
          await userRepository.getCurrentUser();
      return refreshed.fold((ApiException l) => Left(l.message), (
        Tuple2<Salon?, User> data,
      ) async {
        if (data.value1 == null) {
          return Left(LocaleKeys.error_happened.tr());
        }

        final Salon refreshedSalon = data.value1!;
        final AppServices app = GetIt.I<AppServices>();
        await app.setUser(data.value2);
        await app.updateSalon(refreshedSalon);

        try {
          final SalonRepository salonRepository = SalonRepository(
            userId: data.value2.id,
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: refreshedSalon.id,
          );
          final Either<ApiException, SalonSettings> settingsResult =
              await salonRepository.getSalonSettings();
          settingsResult.fold((ApiException _) {}, (SalonSettings settings) {
            if (GetIt.I.isRegistered<UserSettingsCubit>()) {
              GetIt.I<UserSettingsCubit>().updateSalonSettings(settings);
            }
          });
        } catch (_) {}

        return Right(Tuple2<Salon, User>(refreshedSalon, data.value2));
      });
    } on ApiException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left(e.toString());
    }
  }

  String? _phoneCountryCurrency() {
    try {
      cp.Country phoneCountry = CountryHelper.getInitialPhoneCountry();
      if (GetIt.I.isRegistered<AppServices>()) {
        final String? dial = GetIt.I<AppServices>().user?.dialCode;
        if (dial != null && dial.isNotEmpty) {
          final cp.Country? parsed = cp.CountryParser.tryParsePhoneCode(dial);
          if (parsed != null) {
            phoneCountry = parsed;
          }
        }
      }
      if (phoneCountry.countryCode.isEmpty) {
        return null;
      }
      final WorldCountry wc = WorldCountry.fromCodeShort(
        phoneCountry.countryCode,
      );
      return wc.currencies?.firstOrNull?.code;
    } catch (_) {
      return null;
    }
  }
}
