import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/notification_model.dart';
import 'package:vendor_cartify/data/providers/notification_api_provider.dart';

class NotificationRepository {
  NotificationRepository({required this._api});

  final NotificationApiProvider _api;

  Future<NotificationsPageResult> fetchNotifications({
    String type = 'all',
    int page = 1,
  }) async {
    final response = await _api.getNotifications(type: type, page: page);
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid notifications response.');
    }

    final data = Map<String, dynamic>.from(body['data'] as Map);
    final rawItems = data['items'] is List ? data['items'] as List : const [];
    final items = rawItems
        .map(
          (e) => VendorNotificationModel.fromJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();

    final pagination = body['pagination'] is Map
        ? Map<String, dynamic>.from(body['pagination'] as Map)
        : const <String, dynamic>{};

    return NotificationsPageResult(
      items: items,
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  Future<void> markAsRead(String id) => _api.markRead(id);

  Future<void> markAllAsRead() => _api.markAllRead();
}
