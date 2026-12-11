import 'package:vendor_cartify/data/models/city_model.dart';

class VendorProfileModel {
  const VendorProfileModel({
    this.businessName = '',
    this.businessAddress = '',
    this.businessLogo = '',
    this.accountStatus = 'active',
    this.commissionRate = 10,
  });

  final String businessName;
  final String businessAddress;
  final String businessLogo;
  final String accountStatus;
  final num commissionRate;

  factory VendorProfileModel.fromJson(Map<String, dynamic> json) {
    return VendorProfileModel(
      businessName: (json['businessName'] ?? '').toString(),
      businessAddress: (json['businessAddress'] ?? '').toString(),
      businessLogo: (json['businessLogo'] ?? '').toString(),
      accountStatus: (json['accountStatus'] ?? 'active').toString(),
      commissionRate: (json['commissionRate'] is num)
          ? json['commissionRate'] as num
          : num.tryParse('${json['commissionRate'] ?? 10}') ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'businessAddress': businessAddress,
      'businessLogo': businessLogo,
      'accountStatus': accountStatus,
      'commissionRate': commissionRate,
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
