import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/category_model.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/data/providers/product_api_provider.dart';

class ProductRepository {
  ProductRepository({required this._api});

  final ProductApiProvider _api;

  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _api.getCategories();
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

  Future<PaginatedProductsResult> fetchProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
    String? status,
    String? stock,
    String? productType,
    String? sort,
  }) async {
    final response = await _api.getProducts(
      page: page,
      limit: limit,
      search: search,
      categoryId: categoryId,
      status: status,
      stock: stock,
      productType: productType,
      sort: sort,
    );
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const ApiException(message: 'Invalid products response.');
    }

    final items = (body['data'] as List)
        .map(
          (item) => VendorProductModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    final pagination = body['pagination'] is Map
        ? Map<String, dynamic>.from(body['pagination'] as Map)
        : const <String, dynamic>{};

    return PaginatedProductsResult(
      items: items,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      limit: (pagination['limit'] as num?)?.toInt() ?? limit,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  Future<VendorProductModel> createProduct(VendorProductModel product) async {
    final response = await _api.createProduct(product.toPayloadJson());
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to create product.');
    }
    return VendorProductModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<VendorProductModel> updateProduct(VendorProductModel product) async {
    final response =
        await _api.updateProduct(product.id, product.toPayloadJson());
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to update product.');
    }
    return VendorProductModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<VendorProductModel> toggleProductStatus(
    String id,
    bool isActive,
  ) async {
    final response = await _api.toggleProductStatus(id, isActive);
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to update product status.');
    }
    return VendorProductModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<void> deleteProduct(String id) async {
    await _api.deleteProduct(id);
  }

  Future<List<String>> uploadImages(List<String> filePaths) async {
    final response = await _api.uploadImages(filePaths);
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to upload images.');
    }
    final data = body['data'] as Map;
    final urls = data['urls'];
    if (urls is! List) return const [];
    return urls.map((e) => e.toString()).toList();
  }
}
