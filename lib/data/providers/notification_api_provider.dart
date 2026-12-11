import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class NotificationApiProvider {
  NotificationApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getNotifications({
    String type = 'all',
    int page = 1,
    int limit = 25,
  }) {
    return _network.get(
      ApiConstants.vendorNotifications,
      queryParameters: {
        'type': type,
        'page': page,
        'limit': limit,
      },
    );
  }

  Future<Response<dynamic>> markRead(String id) {
    return _network.patch(ApiConstants.vendorNotificationRead(id), data: {});
  }

  Future<Response<dynamic>> markAllRead() {
    return _network.patch(ApiConstants.vendorNotificationsReadAll, data: {});
  }
}
