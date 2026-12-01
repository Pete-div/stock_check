import 'package:stock_check/_lib.dart';

class HomeService extends BaseService {
  /// GET home – everything the Today screen needs. With a bearer [token] the
  /// response also includes "Your companies".
  Future<ServerResponse> getHome({String? token}) =>
      getRequest(ApiPaths.home, token: token, label: 'Get Home');
}
