import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class ProductApiProvider {
  ProductApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getCategories() {
    return _network.get(ApiConstants.vendorCategories);
  }

  Future<Response<dynamic>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
    String? status,
    String? stock,
    String? productType,
    String? sort,
  }) {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
      if (status != null && status != 'all') 'status': status,
      if (stock != null && stock != 'all') 'stock': stock,
      if (productType != null && productType != 'all')
        'productType': productType,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
    };

    return _network.get(ApiConstants.vendorProducts, queryParameters: params);
  }

  Future<Response<dynamic>> createProduct(Map<String, dynamic> payload) {
    return _network.post(ApiConstants.vendorProducts, data: payload);
  }

  Future<Response<dynamic>> updateProduct(
    String id,
    Map<String, dynamic> payload,
  ) {
    return _network.put(ApiConstants.vendorProductById(id), data: payload);
  }

  Future<Response<dynamic>> toggleProductStatus(String id, bool isActive) {
    return _network.patch(
      ApiConstants.vendorProductStatus(id),
      data: {'isActive': isActive},
    );
  }

  Future<Response<dynamic>> deleteProduct(String id) {
    return _network.delete(ApiConstants.vendorProductById(id));
  }

  Future<Response<dynamic>> uploadImages(List<String> filePaths) async {
    final formData = FormData();
    for (final filePath in filePaths) {
      formData.files.add(
        MapEntry(
          'images',
          await MultipartFile.fromFile(filePath),
        ),
      );
    }
    return _network.post(ApiConstants.vendorUploadProductImages, data: formData);
  }
}
