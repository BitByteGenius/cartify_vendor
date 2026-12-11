class VendorNotificationModel {
  const VendorNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.isRead = false,
    this.referenceId = '',
    this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String referenceId;
  final DateTime? createdAt;

  VendorNotificationModel copyWith({bool? isRead}) {
    return VendorNotificationModel(
      id: id,
      type: type,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      referenceId: referenceId,
      createdAt: createdAt,
    );
  }

  factory VendorNotificationModel.fromJson(Map<String, dynamic> json) {
    return VendorNotificationModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: (json['type'] ?? 'admin_announcement').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      isRead: json['isRead'] is bool ? json['isRead'] as bool : false,
      referenceId: (json['referenceId'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class NotificationsPageResult {
  const NotificationsPageResult({
    required this.items,
    required this.unreadCount,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<VendorNotificationModel> items;
  final int unreadCount;
  final int total;
  final int page;
  final int totalPages;
}
