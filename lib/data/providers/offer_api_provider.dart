import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class OfferApiProvider {
  OfferApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getOffers() {
    return _network.get(ApiConstants.vendorOffers);
  }

  Future<Response<dynamic>> upsertOffer({
    required String productId,
    required String discountType,
    required double discountValue,
    DateTime? startDate,
    DateTime? endDate,
    required bool isActive,
  }) {
    return _network.put(
      ApiConstants.vendorOfferByProduct(productId),
      data: {
        'discountType': discountType,
        'discountValue': discountValue,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
        'isActive': isActive,
      },
    );
  }

  Future<Response<dynamic>> toggleOffer(String productId, bool isActive) {
    return _network.patch(
      ApiConstants.vendorOfferToggle(productId),
      data: {'isActive': isActive},
    );
  }
}
