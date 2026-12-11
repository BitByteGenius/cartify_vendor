import 'package:get/get.dart';
import 'package:vendor_cartify/data/models/notification_model.dart';
import 'package:vendor_cartify/features/notifications/repositories/notification_repository.dart';

class NotificationController extends GetxController {
  NotificationController({
    required this._repository,
    this.autoLoad = true,
  });

  final NotificationRepository _repository;
  final bool autoLoad;

  final RxList<VendorNotificationModel> notifications =
      <VendorNotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString activeFilter = 'all'.obs; // all, orders, stock, payments, admin

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadNotifications();
    }
  }

  Future<void> loadNotifications() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _repository.fetchNotifications(
        type: activeFilter.value,
      );
      notifications.assignAll(result.items);
      unreadCount.value = result.unreadCount;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String filter) {
    activeFilter.value = filter;
    loadNotifications();
  }

  Future<void> markRead(VendorNotificationModel item) async {
    if (item.isRead) return;
    final idx = notifications.indexWhere((n) => n.id == item.id);
    if (idx != -1) {
      notifications[idx] = item.copyWith(isRead: true);
    }
    if (unreadCount.value > 0) {
      unreadCount.value = unreadCount.value - 1;
    }

    try {
      await _repository.markAsRead(item.id);
    } catch (_) {
      await loadNotifications();
    }
  }

  Future<void> markAllRead() async {
    if (unreadCount.value == 0) return;
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
    unreadCount.value = 0;
    try {
      await _repository.markAllAsRead();
    } catch (_) {
      await loadNotifications();
    }
  }
}
