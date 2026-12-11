import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/dashboard_model.dart';
import 'package:vendor_cartify/data/providers/dashboard_api_provider.dart';

class DashboardRepository {
  DashboardRepository({required this._api});

  final DashboardApiProvider _api;

  Future<DashboardSummaryModel> fetchDashboard() async {
    final response = await _api.getDashboard();
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(
        message: 'Invalid dashboard response from server.',
      );
    }
    return DashboardSummaryModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }
}
