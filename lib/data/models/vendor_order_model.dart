import 'package:vendor_cartify/core/utils/formatters.dart';

double _toDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? fallback;
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? fallback;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

String orderStatusLabel(String status) {
  switch (status.toLowerCase()) {
    case 'new':
    case 'pending':
      return 'New Order';
    case 'accepted':
      return 'Accepted';
    case 'processing':
      return 'Processing';
    case 'ready_for_dispatch':
      return 'Ready for Dispatch';
    case 'out_for_delivery':
    case 'shipped':
      return 'Out for Delivery';
    case 'delivered':
      return 'Delivered';
    case 'cancelled':
      return 'Cancelled';
    case 'returned':
      return 'Returned';
    default:
      return status;
  }
}

class OrderCustomerModel {
  const OrderCustomerModel({
    this.id = '',
    this.name = 'Customer',
    this.email = '',
    this.phone = '',
  });

  final String id;
  final String name;
  final String email;
  final String phone;

  factory OrderCustomerModel.fromJson(Map<String, dynamic> json) {
    return OrderCustomerModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Customer').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
    );
  }
}

class OrderAddressModel {
  const OrderAddressModel({
    this.name = '',
    this.phoneNumber = '',
    this.street = '',
    this.city = '',
    this.state = '',
    this.postalCode = '',
    this.country = '',
  });

  final String name;
  final String phoneNumber;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  String get fullAddress {
    final parts = [street, city, state, postalCode, country]
        .where((p) => p.trim().isNotEmpty)
        .toList();
    return parts.isEmpty ? 'No delivery address provided' : parts.join(', ');
  }

  factory OrderAddressModel.fromJson(Map<String, dynamic> json) {
    return OrderAddressModel(
      name: (json['name'] ?? json['Name'] ?? '').toString(),
      phoneNumber:
          (json['phoneNumber'] ?? json['PhoneNumber'] ?? '').toString(),
      street: (json['street'] ?? json['Street'] ?? '').toString(),
      city: (json['city'] ?? json['City'] ?? '').toString(),
      state: (json['state'] ?? json['State'] ?? '').toString(),
      postalCode:
          (json['postalCode'] ?? json['PostalCode'] ?? '').toString(),
      country: (json['country'] ?? json['Country'] ?? '').toString(),
    );
  }
}

class OrderLineItemModel {
  const OrderLineItemModel({
    this.productId = '',
    this.title = 'Item',
    this.image = '',
    this.brandName = '',
    this.price = 0,
    this.quantity = 1,
  });

  final String productId;
  final String title;
  final String image;
  final String brandName;
  final double price;
  final int quantity;

  double get lineTotal => price * quantity;

  factory OrderLineItemModel.fromJson(Map<String, dynamic> json) {
    final qty = _toInt(json['quantity'], 1);
    final unit = _toDouble(json['price'] ?? json['unitPrice']);
    return OrderLineItemModel(
      productId: (json['productId'] ?? '').toString(),
      title: (json['title'] ?? 'Item').toString(),
      image: (json['image'] ?? '').toString(),
      brandName: (json['brandName'] ?? '').toString(),
      price: unit,
      quantity: qty,
    );
  }
}

class OrderTimelineEntryModel {
  const OrderTimelineEntryModel({
    required this.status,
    this.note = '',
    this.timestamp,
    this.actorRole = 'system',
  });

  final String status;
  final String note;
  final DateTime? timestamp;
  final String actorRole;

  factory OrderTimelineEntryModel.fromJson(Map<String, dynamic> json) {
    return OrderTimelineEntryModel(
      status: (json['status'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
      actorRole: (json['actorRole'] ?? 'system').toString(),
    );
  }
}

class VendorOrderModel {
  const VendorOrderModel({
    required this.id,
    required this.status,
    required this.totalAmount,
    required this.paymentMethod,
    this.paymentStatus = 'pending',
    this.settlementStatus = 'pending',
    this.discountAmount = 0,
    this.deliveryCharge = 0,
    this.rejectionReason = '',
    this.customer = const OrderCustomerModel(),
    this.address,
    this.items = const [],
    this.timeline = const [],
    this.allowedNextStatuses = const [],
    this.orderDate,
    this.deliveryDate,
  });

  final String id;
  final String status;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String settlementStatus;
  final double discountAmount;
  final double deliveryCharge;
  final String rejectionReason;
  final OrderCustomerModel customer;
  final OrderAddressModel? address;
  final List<OrderLineItemModel> items;
  final List<OrderTimelineEntryModel> timeline;
  final List<String> allowedNextStatuses;
  final DateTime? orderDate;
  final DateTime? deliveryDate;

  String get shortId =>
      id.length > 8 ? '#${id.substring(id.length - 8).toUpperCase()}' : '#$id';

  String get displayStatus => orderStatusLabel(status);

  double get subtotal {
    if (items.isNotEmpty) {
      return items.fold(0.0, (sum, item) => sum + item.lineTotal);
    }
    return (totalAmount + discountAmount - deliveryCharge)
        .clamp(0.0, double.infinity);
  }

  bool get canAccept {
    final s = status.toLowerCase();
    return s == 'new' || s == 'pending';
  }

  bool get canReject => allowedNextStatuses.contains('cancelled');

  List<String> get forwardStatuses => allowedNextStatuses
      .where((s) => s != 'cancelled' && s != 'shipped')
      .toList();

  factory VendorOrderModel.fromJson(Map<String, dynamic> json) {
    final rawItemsContainer = json['items'];
    final rawLineItems = rawItemsContainer is Map
        ? (rawItemsContainer['items'] is List
            ? rawItemsContainer['items'] as List
            : const [])
        : (rawItemsContainer is List ? rawItemsContainer : const []);

    final rawTimeline = json['timeline'] is List ? json['timeline'] as List : const [];
    final rawNext = json['allowedNextStatuses'] is List
        ? json['allowedNextStatuses'] as List
        : const [];

    final rawAddr = json['address'];
    return VendorOrderModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      status: (json['status'] ?? 'processing').toString(),
      totalAmount: _toDouble(json['totalAmount']),
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      paymentStatus: (json['paymentStatus'] ?? 'pending').toString(),
      settlementStatus: (json['settlementStatus'] ?? 'pending').toString(),
      discountAmount: _toDouble(json['discountAmount']),
      deliveryCharge: _toDouble(json['deliveryCharge']),
      rejectionReason: (json['rejectionReason'] ?? '').toString(),
      customer: OrderCustomerModel.fromJson(_asMap(json['customer'])),
      address: rawAddr is Map ? OrderAddressModel.fromJson(_asMap(rawAddr)) : null,
      items: rawLineItems
          .map((e) => OrderLineItemModel.fromJson(_asMap(e)))
          .toList(),
      timeline: rawTimeline
          .map((e) => OrderTimelineEntryModel.fromJson(_asMap(e)))
          .toList(),
      allowedNextStatuses: rawNext.map((e) => e.toString()).toList(),
      orderDate: json['orderDate'] != null
          ? DateTime.tryParse(json['orderDate'].toString())
          : null,
      deliveryDate: json['deliveryDate'] != null
          ? DateTime.tryParse(json['deliveryDate'].toString())
          : null,
    );
  }
}

class OrderInvoiceModel {
  const OrderInvoiceModel({
    required this.invoiceNumber,
    required this.orderId,
    required this.vendorBusinessName,
    required this.vendorCity,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.discountAmount,
    required this.deliveryCharge,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.deliveryAddress,
  });

  final String invoiceNumber;
  final String orderId;
  final String vendorBusinessName;
  final String vendorCity;
  final String customerName;
  final List<OrderLineItemModel> items;
  final double subtotal;
  final double discountAmount;
  final double deliveryCharge;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final OrderAddressModel? deliveryAddress;

  factory OrderInvoiceModel.fromJson(Map<String, dynamic> json) {
    final vendorMap = _asMap(json['vendor']);
    final customerMap = _asMap(json['customer']);
    final rawItems = json['items'] is List ? json['items'] as List : const [];
    final rawAddress = json['deliveryAddress'];

    return OrderInvoiceModel(
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      orderId: (json['orderId'] ?? '').toString(),
      vendorBusinessName: (vendorMap['businessName'] ?? '').toString(),
      vendorCity: (vendorMap['city'] ?? '').toString(),
      customerName: (customerMap['name'] ?? 'Customer').toString(),
      items:
          rawItems.map((e) => OrderLineItemModel.fromJson(_asMap(e))).toList(),
      subtotal: _toDouble(json['subtotal']),
      discountAmount: _toDouble(json['discountAmount']),
      deliveryCharge: _toDouble(json['deliveryCharge']),
      totalAmount: _toDouble(json['totalAmount']),
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      paymentStatus: (json['paymentStatus'] ?? '').toString(),
      deliveryAddress:
          rawAddress is Map ? OrderAddressModel.fromJson(_asMap(rawAddress)) : null,
    );
  }

  String toPlainText() {
    final buffer = StringBuffer()
      ..writeln('INVOICE $invoiceNumber')
      ..writeln('$vendorBusinessName ($vendorCity)')
      ..writeln('Customer: $customerName')
      ..writeln('Payment: $paymentMethod ($paymentStatus)')
      ..writeln('--- Items ---');
    for (final item in items) {
      buffer.writeln(
        '${item.title} x${item.quantity} = ${AppFormatters.currency(item.lineTotal)}',
      );
    }
    buffer
      ..writeln('--- Summary ---')
      ..writeln('Subtotal: ${AppFormatters.currency(subtotal)}')
      ..writeln('Discount: -${AppFormatters.currency(discountAmount)}')
      ..writeln('Delivery: ${AppFormatters.currency(deliveryCharge)}')
      ..writeln('Total: ${AppFormatters.currency(totalAmount)}');
    return buffer.toString();
  }
}

class PaginatedOrdersResult {
  const PaginatedOrdersResult({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<VendorOrderModel> items;
  final int total;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
