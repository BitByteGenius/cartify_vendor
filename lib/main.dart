import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/app.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/data/providers/auth_api_provider.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final secureStorage = Get.put(SecureStorageService(), permanent: true);
  final dioClient = Get.put(
    DioClient(storage: secureStorage),
    permanent: true,
  );
  final networkService = Get.put(
    NetworkService(client: dioClient),
    permanent: true,
  );
  final authApiProvider = Get.put(
    AuthApiProvider(network: networkService),
    permanent: true,
  );
  final authRepository = Get.put(
    AuthRepository(api: authApiProvider, storage: secureStorage),
    permanent: true,
  );
  final authController = Get.put(
    AuthController(authRepository: authRepository),
    permanent: true,
  );

  dioClient.setOnUnauthorized(authController.handleSessionExpired);

  runApp(const VendorCartifyApp());
}
