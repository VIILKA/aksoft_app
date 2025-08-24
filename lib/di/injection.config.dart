// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:aksoft_app/data/cache/appointments_cache.dart' as _i65;
import 'package:aksoft_app/data/datasources/appointments_remote_data_source.dart'
    as _i528;
import 'package:aksoft_app/data/mock/%20i_appointments_api.dart' as _i942;
import 'package:aksoft_app/data/repositories/appointment_repository_impl.dart'
    as _i1071;
import 'package:aksoft_app/di/modules.dart' as _i19;
import 'package:aksoft_app/domain/repositories/i_appointment_repository.dart'
    as _i422;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => appModule.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i65.AppointmentsCache>(
      () => _i65.AppointmentsCache(gh<_i460.SharedPreferences>()),
    );
    await gh.factoryAsync<_i942.IAppointmentsApi>(
      () => appModule.api(gh<_i460.SharedPreferences>()),
      preResolve: true,
    );
    gh.lazySingleton<_i528.AppointmentsRemoteDataSource>(
      () => _i528.AppointmentsRemoteDataSource(gh<_i942.IAppointmentsApi>()),
    );
    gh.lazySingleton<_i422.IAppointmentRepository>(
      () => _i1071.AppointmentRepositoryImpl(
        gh<_i528.AppointmentsRemoteDataSource>(),
        gh<_i65.AppointmentsCache>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i19.AppModule {}
