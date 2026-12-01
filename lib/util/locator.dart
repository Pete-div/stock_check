import 'package:get_it/get_it.dart';
import 'package:stock_check/_lib.dart';

GetIt locator = GetIt.instance;

void setUpLocator() {
  void register<T extends Object>(T Function() create) {
    if (!locator.isRegistered<T>()) locator.registerLazySingleton<T>(create);
  }

  register<AuthService>(AuthService.new);
  register<AppService>(AppService.new);
  register<DividendService>(DividendService.new);
  register<HomeService>(HomeService.new);
}
