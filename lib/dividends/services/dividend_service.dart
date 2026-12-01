import 'package:stock_check/_lib.dart';

class DividendService extends BaseService {
  /// GET dividends – every declared dividend with open / to-be-paid /
  /// paid counts. Public data, so no token is needed.
  Future<ServerResponse> getCalendar([
    DividendCalendarRequest request = const DividendCalendarRequest(),
  ]) {
    return getRequest(
      ApiPaths.dividends,
      queryParameters: request.toQuery().isEmpty ? null : request.toQuery(),
      label: 'Get Dividend Calendar',
    );
  }
}
