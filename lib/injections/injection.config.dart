// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:three_poles_core_app/data/base/api_base.dart' as _i190;

import '../bloc/available_roles/available_roles_cubit.dart' as _i643;
import '../core/services/image_compression_service.dart' as _i347;
import '../core/services/image_compression_service_impl.dart' as _i666;
import '../data/repositories/salon_repository.dart' as _i286;
import '../data/repositories/user_repository.dart' as _i977;
import '../services/callback_manager.dart' as _i434;
import '../utilities/timezone_helper.dart' as _i802;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i434.CallbackManager>(() => _i434.CallbackManager());
    gh.factory<_i286.SalonRepository>(
      () => _i286.SalonRepository(
        apiBaseHelper: gh<_i190.ApiBaseHelper>(),
        salonId: gh<String>(),
        userId: gh<String>(),
      ),
    );
    gh.lazySingleton<_i643.AvailableRolesCubit>(
      () => _i643.AvailableRolesCubit(gh<_i977.UserRepository>()),
    );
    gh.lazySingleton<_i347.ImageCompressionService>(
      () => _i666.ImageCompressionServiceImpl(),
    );
    gh.lazySingleton<_i802.ITimezoneService>(
      () => _i802.TimezoneService(gh<_i802.TimezoneConfig>()),
    );
    return this;
  }
}
