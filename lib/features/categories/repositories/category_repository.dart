import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/category_model.dart';
import 'package:vendor_cartify/data/providers/category_api_provider.dart';

class CategoryRepository {
  CategoryRepository({required this._api});

  final CategoryApiProvider _api;

  Future<List<CategoryModel>> fetchApprovedCategories() async {
    final response = await _api.getApprovedCategories();
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const ApiException(message: 'Invalid categories response.');
    }

    return (body['data'] as List)
        .map(
          (item) => CategoryModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }
}
