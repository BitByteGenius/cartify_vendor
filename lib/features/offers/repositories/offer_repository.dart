import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/offer_model.dart';
import 'package:vendor_cartify/data/providers/offer_api_provider.dart';

class OfferRepository {
  OfferRepository({required this._api});

  final OfferApiProvider _api;

  Future<List<ProductOfferModel>> fetchOffers() async {
    final response = await _api.getOffers();
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const ApiException(message: 'Invalid offers response.');
    }
    return (body['data'] as List)
        .map(
          (item) => ProductOfferModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<ProductOfferModel> saveOffer({
    required String productId,
    required String discountType,
    required double discountValue,
    DateTime? startDate,
    DateTime? endDate,
    required bool isActive,
  }) async {
    final response = await _api.upsertOffer(
      productId: productId,
      discountType: discountType,
      discountValue: discountValue,
      startDate: startDate,
      endDate: endDate,
      isActive: isActive,
    );
    return _parseOffer(response.data);
  }

  Future<ProductOfferModel> toggleOffer(String productId, bool isActive) async {
    final response = await _api.toggleOffer(productId, isActive);
    return _parseOffer(response.data);
  }

  ProductOfferModel _parseOffer(dynamic body) {
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid offer payload.');
    }
    return ProductOfferModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }
}
