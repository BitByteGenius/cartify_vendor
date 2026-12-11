import 'package:vendor_cartify/data/models/city_model.dart';

class NotificationPreferencesModel {
  const NotificationPreferencesModel({
    this.orderAlerts = true,
    this.stockAlerts = true,
    this.paymentAlerts = true,
    this.adminAnnouncements = true,
  });

  final bool orderAlerts;
  final bool stockAlerts;
  final bool paymentAlerts;
  final bool adminAnnouncements;

  factory NotificationPreferencesModel.fromJson(Map<String, dynamic> json) {
    return NotificationPreferencesModel(
      orderAlerts:
          json['orderAlerts'] is bool ? json['orderAlerts'] as bool : true,
      stockAlerts:
          json['stockAlerts'] is bool ? json['stockAlerts'] as bool : true,
      paymentAlerts:
          json['paymentAlerts'] is bool ? json['paymentAlerts'] as bool : true,
      adminAnnouncements: json['adminAnnouncements'] is bool
          ? json['adminAnnouncements'] as bool
          : true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderAlerts': orderAlerts,
      'stockAlerts': stockAlerts,
      'paymentAlerts': paymentAlerts,
      'adminAnnouncements': adminAnnouncements,
    };
  }
}

class VendorProfileModel {
  const VendorProfileModel({
    this.businessName = '',
    this.businessAddress = '',
    this.businessLogo = '',
    this.accountStatus = 'active',
    this.commissionRate = 10,
    this.canFeatureProducts = true,
    this.canManageDiscounts = true,
    this.notificationPreferences = const NotificationPreferencesModel(),
  });

  final String businessName;
  final String businessAddress;
  final String businessLogo;
  final String accountStatus;
  final num commissionRate;
  final bool canFeatureProducts;
  final bool canManageDiscounts;
  final NotificationPreferencesModel notificationPreferences;

  factory VendorProfileModel.fromJson(Map<String, dynamic> json) {
    final rawPrefs = json['notificationPreferences'];
    return VendorProfileModel(
      businessName: (json['businessName'] ?? '').toString(),
      businessAddress: (json['businessAddress'] ?? '').toString(),
      businessLogo: (json['businessLogo'] ?? '').toString(),
      accountStatus: (json['accountStatus'] ?? 'active').toString(),
      commissionRate: (json['commissionRate'] is num)
          ? json['commissionRate'] as num
          : num.tryParse('${json['commissionRate'] ?? 10}') ?? 10,
      canFeatureProducts: json['canFeatureProducts'] is bool
          ? json['canFeatureProducts'] as bool
          : true,
      canManageDiscounts: json['canManageDiscounts'] is bool
          ? json['canManageDiscounts'] as bool
          : true,
      notificationPreferences: rawPrefs is Map
          ? NotificationPreferencesModel.fromJson(
              Map<String, dynamic>.from(rawPrefs),
            )
          : const NotificationPreferencesModel(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'businessAddress': businessAddress,
      'businessLogo': businessLogo,
      'accountStatus': accountStatus,
      'commissionRate': commissionRate,
      'canFeatureProducts': canFeatureProducts,
      'canManageDiscounts': canManageDiscounts,
      'notificationPreferences': notificationPreferences.toJson(),
    };
  }
}

class VendorUserModel {
  const VendorUserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.role,
    this.profilePicture = '',
    this.isActive = true,
    this.isEmailVerified = false,
    this.assignedCity,
    this.vendorProfile,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String phoneNumber;
  final String role;
  final String profilePicture;
  final bool isActive;
  final bool isEmailVerified;
  final CityModel? assignedCity;
  final VendorProfileModel? vendorProfile;

  String get fullName => '$firstName $lastName'.trim();

  String get displayBusinessName {
    final biz = vendorProfile?.businessName.trim() ?? '';
    if (biz.isNotEmpty) return biz;
    return fullName.isNotEmpty ? fullName : email;
  }

  String get accountStatus => vendorProfile?.accountStatus ?? 'active';

  factory VendorUserModel.fromJson(Map<String, dynamic> json) {
    CityModel? city;
    final rawCity = json['assignedCity'];
    if (rawCity is Map<String, dynamic>) {
      city = CityModel.fromJson(rawCity);
    } else if (rawCity is Map) {
      city = CityModel.fromJson(Map<String, dynamic>.from(rawCity));
    }

    VendorProfileModel? profile;
    final rawProfile = json['vendorProfile'];
    if (rawProfile is Map<String, dynamic>) {
      profile = VendorProfileModel.fromJson(rawProfile);
    } else if (rawProfile is Map) {
      profile = VendorProfileModel.fromJson(Map<String, dynamic>.from(rawProfile));
    }

    return VendorUserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      firstName: (json['firstName'] ?? '').toString(),
      lastName: (json['lastName'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      profilePicture: (json['profilePicture'] ?? '').toString(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      isEmailVerified: json['isEmailVerified'] is bool
          ? json['isEmailVerified'] as bool
          : false,
      assignedCity: city,
      vendorProfile: profile,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role,
      'profilePicture': profilePicture,
      'isActive': isActive,
      'isEmailVerified': isEmailVerified,
      'assignedCity': assignedCity?.toJson(),
      'vendorProfile': vendorProfile?.toJson(),
    };
  }
}
