import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';

class CompleteAccountRepository {
  final SalonRepository salonRepository;
  final UserRepository userRepository;

  CompleteAccountRepository({
    required this.salonRepository,
    required this.userRepository,
  });

  Future<Either<ApiException, Tuple2<Salon, User>>> getCurrentUser() =>
      userRepository.getCurrentUser();

  Future<Either<String, Tuple2<Salon, User>>> submit({
    String? salonName,
    PlaceGeometry? placeGeometry,
    PlatformFile? logo,
    PlatformFile? commercialRegister,
  }) async {
    final bool hasAnyChange =
        (salonName?.trim().isNotEmpty ?? false) ||
        placeGeometry != null ||
        logo != null ||
        commercialRegister != null;
    if (!hasAnyChange) {
      return const Left('No changes');
    }

    MultipartFile? salonLogoFile;
    MultipartFile? commercialRegisterFile;

    await Future.wait(<Future<void>>[
      if (logo != null)
        logo.createMultipartFile().then((MultipartFile f) => salonLogoFile = f),
      if (commercialRegister != null)
        commercialRegister.createMultipartFile().then(
          (MultipartFile f) => commercialRegisterFile = f,
        ),
    ]);

    String? error;

    await Future.wait(<Future<void>>[
      if (placeGeometry != null || commercialRegisterFile != null)
        salonRepository
            .updateSalon(
              salonId: salonRepository.salonId ?? '',
              placeGeometry: placeGeometry,
              commercialRegister: commercialRegisterFile,
            )
            .then(
              (Either<ApiException, Salon> r) =>
                  r.fold((ApiException l) => error ??= l.message, (_) {}),
            ),
      if ((salonName?.isNotEmpty ?? false) || salonLogoFile != null)
        userRepository
            .updateUser(
              userId: userRepository.userId ?? '',
              name: salonName,
              userImage: salonLogoFile,
            )
            .then(
              (Either<ApiException, User> r) =>
                  r.fold((ApiException l) => error ??= l.message, (_) {}),
            ),
    ]);

    if (error != null) {
      return Left(error!);
    }

    final Either<ApiException, Tuple2<Salon, User>> refreshed =
        await userRepository.getCurrentUser();
    return refreshed.fold((ApiException l) => Left(l.message), (
      Tuple2<Salon, User> data,
    ) async {
      // Update global cache so UI reflects latest models
      final AppServices app = GetIt.I<AppServices>();
      await app.setUser(data.value2);
      await app.updateSalon(data.value1);
      return Right(data);
    });
  }
}
