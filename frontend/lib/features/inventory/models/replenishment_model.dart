class ReorderingRuleModel {
  final int? id;
  final int productId;
  final String productName;
  final String? productRef;
  final int? locationId;
  final String? locationFullName;
  final double onHandQty;
  final double forecastedQty;
  final double minQty;
  final double maxQty;
  final double multipleQty;
  final double toOrderQty;
  final String route; // BUY, MANUFACTURE
  final String? preferredVendor;
  final double? vendorPrice;
  final String triggerMode; // MANUAL, AUTO
  final bool active;

  const ReorderingRuleModel({
    this.id,
    required this.productId,
    this.productName = '',
    this.productRef,
    this.locationId,
    this.locationFullName,
    this.onHandQty = 0,
    this.forecastedQty = 0,
    this.minQty = 0,
    this.maxQty = 0,
    this.multipleQty = 1,
    this.toOrderQty = 0,
    this.route = 'BUY',
    this.preferredVendor,
    this.vendorPrice,
    this.triggerMode = 'MANUAL',
    this.active = true,
  });

  factory ReorderingRuleModel.fromJson(Map<String, dynamic> json) => ReorderingRuleModel(
        id: (json['id'] as num?)?.toInt(),
        productId: (json['productId'] as num).toInt(),
        productName: (json['productName'] as String?) ?? '',
        productRef: json['productRef'] as String?,
        locationId: (json['locationId'] as num?)?.toInt(),
        locationFullName: json['locationFullName'] as String?,
        onHandQty: (json['onHandQty'] as num?)?.toDouble() ?? 0,
        forecastedQty: (json['forecastedQty'] as num?)?.toDouble() ?? 0,
        minQty: (json['minQty'] as num?)?.toDouble() ?? 0,
        maxQty: (json['maxQty'] as num?)?.toDouble() ?? 0,
        multipleQty: (json['multipleQty'] as num?)?.toDouble() ?? 1,
        toOrderQty: (json['toOrderQty'] as num?)?.toDouble() ?? 0,
        route: (json['route'] as String?) ?? 'BUY',
        preferredVendor: json['preferredVendor'] as String?,
        vendorPrice: (json['vendorPrice'] as num?)?.toDouble(),
        triggerMode: (json['triggerMode'] as String?) ?? 'MANUAL',
        active: (json['active'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'productId': productId,
        'locationId': locationId,
        'minQty': minQty,
        'maxQty': maxQty,
        'multipleQty': multipleQty,
        'route': route,
        'preferredVendor': preferredVendor,
        'vendorPrice': vendorPrice,
        'triggerMode': triggerMode,
        'active': active,
      };
}
