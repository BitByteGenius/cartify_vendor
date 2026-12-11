import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/analytics_model.dart';
import 'package:vendor_cartify/data/providers/analytics_api_provider.dart';

class AnalyticsRepository {
  AnalyticsRepository({required this._api});

  final AnalyticsApiProvider _api;

  Future<VendorAnalyticsModel> fetchAnalytics({
    required String preset,
    DateTime? from,
    DateTime? to,
  }) async {
    final response = await _api.getAnalytics(
      preset: preset,
      from: from?.toIso8601String(),
      to: to?.toIso8601String(),
    );

    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid analytics response.');
    }
    return VendorAnalyticsModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }
}
