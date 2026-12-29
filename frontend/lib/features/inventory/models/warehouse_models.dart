class WarehouseModel {
  final int? id;
  final String name;
  final String shortName;
  final String companyName;
  final String? address;
  final bool active;

  const WarehouseModel({
    this.id,
    required this.name,
    required this.shortName,
    this.companyName = 'EthioRP',
    this.address,
    this.active = true,
  });

  factory WarehouseModel.fromJson(Map<String, dynamic> json) => WarehouseModel(
        id: (json['id'] as num?)?.toInt(),
        name: (json['name'] as String?) ?? '',
        shortName: (json['shortName'] as String?) ?? '',
        companyName: (json['companyName'] as String?) ?? 'EthioRP',
        address: json['address'] as String?,
        active: (json['active'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'shortName': shortName,
        'companyName': companyName,
        'address': address,
        'active': active,
      };
}

class StockLocationModel {
  final int? id;
  final String name;
  final String fullName;
  final int? warehouseId;
  final String? warehouseName;
  final int? parentId;
  final String? parentFullName;
  final String locationType; // INTERNAL, VENDOR, CUSTOMER, INVENTORY_LOSS, PRODUCTION, TRANSIT, VIEW
  final bool scrapLocation;
  final bool returnLocation;
  final String? barcode;
  final bool active;

  const StockLocationModel({
    this.id,
    required this.name,
    this.fullName = '',
    this.warehouseId,
    this.warehouseName,
    this.parentId,
    this.parentFullName,
    this.locationType = 'INTERNAL',
    this.scrapLocation = false,
    this.returnLocation = false,
    this.barcode,
    this.active = true,
  });

  factory StockLocationModel.fromJson(Map<String, dynamic> json) => StockLocationModel(
        id: (json['id'] as num?)?.toInt(),
        name: (json['name'] as String?) ?? '',
        fullName: (json['fullName'] as String?) ?? '',
        warehouseId: (json['warehouseId'] as num?)?.toInt(),
        warehouseName: json['warehouseName'] as String?,
        parentId: (json['parentId'] as num?)?.toInt(),
        parentFullName: json['parentFullName'] as String?,
        locationType: (json['locationType'] as String?) ?? 'INTERNAL',
        scrapLocation: (json['scrapLocation'] as bool?) ?? false,
        returnLocation: (json['returnLocation'] as bool?) ?? false,
        barcode: json['barcode'] as String?,
        active: (json['active'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'warehouseId': warehouseId,
        'parentId': parentId,
        'locationType': locationType,
        'scrapLocation': scrapLocation,
        'returnLocation': returnLocation,
        'barcode': barcode,
        'active': active,
      };
}

class StockQuantModel {
  final int id;
  final int productId;
  final String productName;
  final String? productRef;
  final String? trackingMethod;
  final int locationId;
  final String locationFullName;
  final String? lotNumber;
  final double quantity;
  final double reservedQuantity;
  final double availableQuantity;

  const StockQuantModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.productRef,
    this.trackingMethod,
    required this.locationId,
    required this.locationFullName,
    this.lotNumber,
    required this.quantity,
    required this.reservedQuantity,
    required this.availableQuantity,
  });

  factory StockQuantModel.fromJson(Map<String, dynamic> json) => StockQuantModel(
        id: (json['id'] as num).toInt(),
        productId: (json['productId'] as num).toInt(),
        productName: (json['productName'] as String?) ?? '',
        productRef: json['productRef'] as String?,
        trackingMethod: json['trackingMethod'] as String?,
        locationId: (json['locationId'] as num).toInt(),
        locationFullName: (json['locationFullName'] as String?) ?? '',
        lotNumber: json['lotNumber'] as String?,
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        reservedQuantity: (json['reservedQuantity'] as num?)?.toDouble() ?? 0,
        availableQuantity: (json['availableQuantity'] as num?)?.toDouble() ?? 0,
      );
}
