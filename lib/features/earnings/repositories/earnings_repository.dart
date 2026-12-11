import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/earnings_model.dart';
import 'package:vendor_cartify/data/providers/earnings_api_provider.dart';

class EarningsRepository {
  EarningsRepository({required this._api});

  final EarningsApiProvider _api;

  Future<EarningsOverviewModel> fetchEarnings({String period = 'all'}) async {
    final response = await _api.getEarnings(period: period);
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid earnings response.');
    }
    return EarningsOverviewModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<EarningsReportModel> fetchEarningsReport({
    String period = 'all',
  }) async {
    final response = await _api.getEarningsReport(period: period);
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to generate earnings report.');
    }
    return EarningsReportModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }
}
