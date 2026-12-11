class CityModel {
  const CityModel({
    required this.id,
    required this.name,
    this.state = '',
    this.country = 'India',
    this.code = '',
    this.isActive = true,
  });

  final String id;
  final String name;
  final String state;
  final String country;
  final String code;
  final bool isActive;

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      country: (json['country'] ?? 'India').toString(),
      code: (json['code'] ?? '').toString(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'state': state,
      'country': country,
      'code': code,
      'isActive': isActive,
    };
  }
}
