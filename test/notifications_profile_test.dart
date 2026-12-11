import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/notification_model.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/providers/auth_api_provider.dart';
import 'package:vendor_cartify/data/providers/notification_api_provider.dart';
import 'package:vendor_cartify/data/providers/profile_api_provider.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/notifications/controllers/notification_controller.dart';
import 'package:vendor_cartify/features/notifications/repositories/notification_repository.dart';
import 'package:vendor_cartify/features/notifications/screens/notifications_screen.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';
import 'package:vendor_cartify/features/profile/screens/profile_screen.dart';

import 'widget_test.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
    Get.testMode = false;
  });

  test('VendorNotificationModel & NotificationPreferencesModel parse cleanly', () {
    final notification = VendorNotificationModel.fromJson({
      '_id': 'notif-1',
      'type': 'new_order',
      'title': 'New Order #1042',
      'message': 'Order worth Rs 850 received in Mumbai.',
      'isRead': false,
      'referenceId': 'ord-1042',
      'createdAt': '2026-12-10T10:30:00.000Z',
    });

    expect(notification.id, 'notif-1');
    expect(notification.type, 'new_order');
    expect(notification.isRead, isFalse);
    expect(notification.copyWith(isRead: true).isRead, isTrue);

    final prefs = NotificationPreferencesModel.fromJson({
      'orderAlerts': true,
      'stockAlerts': false,
      'paymentAlerts': true,
      'adminAnnouncements': false,
    });
    expect(prefs.orderAlerts, isTrue);
    expect(prefs.stockAlerts, isFalse);
    expect(prefs.toJson()['adminAnnouncements'], isFalse);
  });

  testWidgets(
    'NotificationsScreen filters notifications and marks items as read',
    (tester) async {
      final requestedTypes = <String>[];
      var markedSingleId = '';
      var markedAll = false;

      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio();
      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/notifications' &&
            options.method == 'GET') {
          final type = (options.queryParameters['type'] ?? 'all').toString();
          requestedTypes.add(type);
          final items = type == 'orders'
              ? [
                  {
                    '_id': 'n1',
                    'type': 'new_order',
                    'title': 'New Order Received',
                    'message': 'Order #501 placed in Mumbai.',
                    'isRead': false,
                    'createdAt': '2026-12-10T09:00:00.000Z',
                  },
                ]
              : [
                  {
                    '_id': 'n1',
                    'type': 'new_order',
                    'title': 'New Order Received',
                    'message': 'Order #501 placed in Mumbai.',
                    'isRead': false,
                    'createdAt': '2026-12-10T09:00:00.000Z',
                  },
                  {
                    '_id': 'n2',
                    'type': 'low_stock',
                    'title': 'Low Stock Alert',
                    'message': 'Organic Tomatoes only 3 left.',
                    'isRead': false,
                    'createdAt': '2026-12-10T08:30:00.000Z',
                  },
                ];
          return jsonResponseBody({
            'success': true,
            'data': {
              'items': items,
              'unreadCount': items.length,
            },
            'pagination': {'total': items.length, 'page': 1, 'totalPages': 1},
          }, 200);
        }
        if (options.path == 'vendor/notifications/n1/read' &&
            options.method == 'PATCH') {
          markedSingleId = 'n1';
          return jsonResponseBody({'success': true}, 200);
        }
        if (options.path == 'vendor/notifications/read-all' &&
            options.method == 'PATCH') {
          markedAll = true;
          return jsonResponseBody({'success': true}, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final network = NetworkService(
        client: DioClient(storage: storage, dio: dio),
      );
      final repo = Get.put(
        NotificationRepository(api: NotificationApiProvider(network: network)),
      );
      final controller = Get.put(NotificationController(repository: repo));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const NotificationsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('New Order Received'), findsOneWidget);
      expect(find.text('Low Stock Alert'), findsOneWidget);
      expect(find.text('Mark All Read'), findsOneWidget);
      expect(controller.unreadCount.value, 2);

      // Tap single unread notification
      await tester.tap(find.text('New Order Received'));
      await tester.pumpAndSettle();
      expect(markedSingleId, 'n1');
      expect(controller.unreadCount.value, 1);

      // Mark all remaining notifications read
      await tester.tap(find.text('Mark All Read'));
      await tester.pumpAndSettle();
      expect(markedAll, isTrue);
      expect(controller.unreadCount.value, 0);

      // Filter by Orders
      await tester.tap(find.widgetWithText(ChoiceChip, 'Orders'));
      await tester.pumpAndSettle();
      expect(requestedTypes, containsAll(['all', 'orders']));
      expect(find.text('Low Stock Alert'), findsNothing);
    },
  );

  testWidgets(
    'ProfileScreen displays locked city and supports Edit Profile, Change Password, Preferences, and Support',
    (tester) async {
      var updatedBusinessName = '';
      var passwordChangeCalled = false;
      bool? savedOrderAlerts;

      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio();
      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/profile' && options.method == 'PUT') {
          final body = options.data as Map<String, dynamic>;
          if (body.containsKey('notificationPreferences')) {
            final prefs = Map<String, dynamic>.from(
              body['notificationPreferences'] as Map,
            );
            savedOrderAlerts = prefs['orderAlerts'] as bool?;
            final updatedVendor = Map<String, dynamic>.from(sampleVendorPayload);
            updatedVendor['vendorProfile'] = {
              ...(updatedVendor['vendorProfile'] as Map<String, dynamic>),
              'notificationPreferences': prefs,
            };
            return jsonResponseBody({
              'success': true,
              'data': {'user': updatedVendor},
            }, 200);
          }

          updatedBusinessName = (body['businessName'] ?? '').toString();
          final updatedVendor = Map<String, dynamic>.from(sampleVendorPayload);
          updatedVendor['firstName'] = body['firstName'] ?? 'Aarav';
          updatedVendor['vendorProfile'] = {
            ...(updatedVendor['vendorProfile'] as Map<String, dynamic>),
            'businessName': updatedBusinessName,
          };
          return jsonResponseBody({
            'success': true,
            'data': {'user': updatedVendor},
          }, 200);
        }
        if (options.path == 'vendor/profile/change-password' &&
            options.method == 'PATCH') {
          passwordChangeCalled = true;
          return jsonResponseBody({'success': true}, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      final network = NetworkService(client: client);
      final authRepo = AuthRepository(
        api: AuthApiProvider(network: network),
        storage: storage,
      );
      final authController = Get.put(
        AuthController(authRepository: authRepo, autoBootstrap: false),
      );
      final initialVendor = VendorUserModel.fromJson(sampleVendorPayload);
      authController.currentVendor.value = initialVendor;

      Get.put(
        ProfileRepository(
          api: ProfileApiProvider(network: network),
          storage: storage,
        ),
      );

      var logoutTriggered = false;

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Obx(
              () => ProfileScreen(
                vendor: authController.currentVendor.value!,
                isLoggingOut: false,
                onLogout: () => logoutTriggered = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FarmToBucket Mumbai Hub'), findsOneWidget);
      expect(find.text('Mumbai, Maharashtra'), findsOneWidget);

      // Edit Profile flow
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(3),
        'FarmToBucket Prime Hub',
      );
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(updatedBusinessName, 'FarmToBucket Prime Hub');
      expect(find.text('FarmToBucket Prime Hub'), findsOneWidget);

      // Notification Preferences flow
      await tester.ensureVisible(find.text('Notification Preferences'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notification Preferences'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Order Alerts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();
      expect(savedOrderAlerts, isFalse);

      // Change Password flow
      await tester.ensureVisible(find.text('Change Password'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'OldPass@1');
      await tester.enterText(find.byType(TextFormField).at(1), 'NewPass@1');
      await tester.enterText(find.byType(TextFormField).at(2), 'NewPass@1');
      await tester.ensureVisible(find.text('Update Password'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();
      expect(passwordChangeCalled, isTrue);

      // Privacy Policy flow
      await tester.ensureVisible(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(find.text('City-Scoped Data Isolation'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Sign Out trigger
      await tester.ensureVisible(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(logoutTriggered, isTrue);
    },
  );
}
