import 'package:aksoft_app/data/mock/%20i_appointments_api.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aksoft_app/data/mock/mock_api.dart';

@module
abstract class AppModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  @preResolve
  Future<IAppointmentsApi> api(SharedPreferences prefs) =>
      MockApi.init(prefs, seed: 42);
}
