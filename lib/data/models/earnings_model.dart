double _asDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? fallback;
}

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? fallback;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

class EarningsSummaryModel {
  const EarningsSummaryModel({
    this.totalSalesCount = 0,
    this.totalSales = 0,
    this.grossRevenue = 0,
    this.commissionRate = 10,
    this.marketplaceCommission = 0,
    this.otherCharges = 0,
    this.refunds = 0,
    this.netEarnings = 0,
    this.pendingSettlement = 0,
    this.paidSettlement = 0,
    this.availableBalance = 0,
  });

  final int totalSalesCount;
  final double totalSales;
  final double grossRevenue;
  final double commissionRate;
  final double marketplaceCommission;
  final double otherCharges;
  final double refunds;
  final double netEarnings;
  final double pendingSettlement;
  final double paidSettlement;
  final double availableBalance;

  factory EarningsSummaryModel.fromJson(Map<String, dynamic> json) {
    return EarningsSummaryModel(
      totalSalesCount: _asInt(json['totalSalesCount']),
      totalSales: _asDouble(json['totalSales']),
      grossRevenue: _asDouble(json['grossRevenue']),
      commissionRate: _asDouble(json['commissionRate'], 10),
      marketplaceCommission: _asDouble(json['marketplaceCommission']),
      otherCharges: _asDouble(json['otherCharges']),
      refunds: _asDouble(json['refunds']),
      netEarnings: _asDouble(json['netEarnings']),
      pendingSettlement: _asDouble(json['pendingSettlement']),
      paidSettlement: _asDouble(json['paidSettlement']),
      availableBalance: _asDouble(json['availableBalance']),
    );
  }
}

class FinancialTransactionModel {
  const FinancialTransactionModel({
    required this.id,
    required this.orderId,
    required this.shortOrderId,
    required this.type,
    required this.amount,
    required this.commissionAmount,
    required this.netAmount,
    required this.status,
    this.paymentMethod = '',
    this.transactionDate,
  });

  final String id;
  final String orderId;
  final String shortOrderId;
  final String type;
  final double amount;
  final double commissionAmount;
  final double netAmount;
  final String status;
  final String paymentMethod;
  final DateTime? transactionDate;

  String get displayType {
    switch (type.toLowerCase()) {
      case 'order_credit':
        return 'Order Earning';
      case 'refund':
        return 'Order Refund';
      case 'commission_deduction':
        return 'Commission';
      default:
        return type;
    }
  }

  factory FinancialTransactionModel.fromJson(Map<String, dynamic> json) {
    return FinancialTransactionModel(
      id: (json['id'] ?? '').toString(),
      orderId: (json['orderId'] ?? '').toString(),
      shortOrderId: (json['shortOrderId'] ?? '').toString(),
      type: (json['type'] ?? 'order_credit').toString(),
      amount: _asDouble(json['amount']),
      commissionAmount: _asDouble(json['commissionAmount']),
      netAmount: _asDouble(json['netAmount']),
      status: (json['status'] ?? 'pending').toString(),
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      transactionDate: json['transactionDate'] != null
          ? DateTime.tryParse(json['transactionDate'].toString())
          : null,
    );
  }
}

class SettlementRecordModel {
  const SettlementRecordModel({
    required this.id,
    required this.settlementNumber,
    required this.amount,
    required this.status,
    this.paymentMethod = 'Bank Transfer',
    this.referenceId = '',
    this.notes = '',
    this.settlementDate,
  });

  final String id;
  final String settlementNumber;
  final double amount;
  final String status;
  final String paymentMethod;
  final String referenceId;
  final String notes;
  final DateTime? settlementDate;

  factory SettlementRecordModel.fromJson(Map<String, dynamic> json) {
    return SettlementRecordModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      settlementNumber: (json['settlementNumber'] ?? '').toString(),
      amount: _asDouble(json['amount']),
      status: (json['status'] ?? 'paid').toString(),
      paymentMethod: (json['paymentMethod'] ?? 'Bank Transfer').toString(),
      referenceId: (json['referenceId'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      settlementDate: json['settlementDate'] != null
          ? DateTime.tryParse(json['settlementDate'].toString())
          : null,
    );
  }
}

class EarningsOverviewModel {
  const EarningsOverviewModel({
    required this.summary,
    required this.transactions,
    required this.settlements,
  });

  final EarningsSummaryModel summary;
  final List<FinancialTransactionModel> transactions;
  final List<SettlementRecordModel> settlements;

  factory EarningsOverviewModel.fromJson(Map<String, dynamic> json) {
    final rawTx =
        json['transactions'] is List ? json['transactions'] as List : const [];
    final rawSet =
        json['settlements'] is List ? json['settlements'] as List : const [];

    return EarningsOverviewModel(
      summary: EarningsSummaryModel.fromJson(_asMap(json['summary'])),
      transactions: rawTx
          .map((e) => FinancialTransactionModel.fromJson(_asMap(e)))
          .toList(),
      settlements: rawSet
          .map((e) => SettlementRecordModel.fromJson(_asMap(e)))
          .toList(),
    );
  }
}

class EarningsReportModel {
  const EarningsReportModel({
    required this.filename,
    required this.csv,
    this.generatedAt,
  });

  final String filename;
  final String csv;
  final DateTime? generatedAt;

  factory EarningsReportModel.fromJson(Map<String, dynamic> json) {
    return EarningsReportModel(
      filename: (json['filename'] ?? 'earnings-report.csv').toString(),
      csv: (json['csv'] ?? '').toString(),
      generatedAt: json['generatedAt'] != null
          ? DateTime.tryParse(json['generatedAt'].toString())
          : null,
    );
  }
}
