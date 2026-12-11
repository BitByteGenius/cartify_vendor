class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.parentId,
    this.image = '',
    this.isActive = true,
    this.isFeatured = false,
    this.productCount = 0,
  });

  final String id;
  final String name;
  final String? parentId;
  final String image;
  final bool isActive;
  final bool isFeatured;
  final int productCount;

  bool get isTopLevel => parentId == null || parentId!.isEmpty;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawParent = json['parentId'];
    final parent = rawParent?.toString().trim();
    return CategoryModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      parentId: (parent == null || parent.isEmpty) ? null : parent,
      image: (json['image'] ?? '').toString(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      isFeatured:
          json['isFeatured'] is bool ? json['isFeatured'] as bool : false,
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
    );
  }
}
