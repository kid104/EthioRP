class ProductModel {
  final int? id;
  final String name;
  final String? internalRef;
  final String productType; // GOODS, SERVICE, COMBO
  final bool canSell;
  final bool canPurchase;
  final String invoicingPolicy;
  final bool trackInventory;
  final String? trackingMethod; // BY_QUANTITY, BY_LOTS, BY_SERIAL
  final double salesPrice;
  final double costPrice;
  final double quantityOnHand;
  final String? salesTaxes;
  final String? purchaseTaxes;
  final String? category;
  final String? companyName;
  final String? imageUrl;
  final String? internalNotes;
  final bool favorite;
  final int variantCount;
  final bool active;

  const ProductModel({
    this.id,
    required this.name,
    this.internalRef,
    this.productType = 'GOODS',
    this.canSell = true,
    this.canPurchase = true,
    this.invoicingPolicy = 'Delivered quantities',
    this.trackInventory = true,
    this.trackingMethod = 'BY_QUANTITY',
    this.salesPrice = 0,
    this.costPrice = 0,
    this.quantityOnHand = 0,
    this.salesTaxes,
    this.purchaseTaxes,
    this.category,
    this.companyName,
    this.imageUrl,
    this.internalNotes,
    this.favorite = false,
    this.variantCount = 1,
    this.active = true,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num?)?.toInt(),
      name: (json['name'] as String?) ?? '',
      internalRef: json['internalRef'] as String?,
      productType: (json['productType'] as String?) ?? 'GOODS',
      canSell: (json['canSell'] as bool?) ?? true,
      canPurchase: (json['canPurchase'] as bool?) ?? true,
      invoicingPolicy: (json['invoicingPolicy'] as String?) ?? 'Delivered quantities',
      trackInventory: (json['trackInventory'] as bool?) ?? true,
      trackingMethod: json['trackingMethod'] as String?,
      salesPrice: (json['salesPrice'] as num?)?.toDouble() ?? 0,
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0,
      quantityOnHand: (json['quantityOnHand'] as num?)?.toDouble() ?? 0,
      salesTaxes: json['salesTaxes'] as String?,
      purchaseTaxes: json['purchaseTaxes'] as String?,
      category: json['category'] as String?,
      companyName: json['companyName'] as String?,
      imageUrl: json['imageUrl'] as String?,
      internalNotes: json['internalNotes'] as String?,
      favorite: (json['favorite'] as bool?) ?? false,
      variantCount: (json['variantCount'] as num?)?.toInt() ?? 1,
      active: (json['active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'internalRef': internalRef,
        'productType': productType,
        'canSell': canSell,
        'canPurchase': canPurchase,
        'invoicingPolicy': invoicingPolicy,
        'trackInventory': trackInventory,
        'trackingMethod': trackingMethod,
        'salesPrice': salesPrice,
        'costPrice': costPrice,
        'quantityOnHand': quantityOnHand,
        'salesTaxes': salesTaxes,
        'purchaseTaxes': purchaseTaxes,
        'category': category,
        'companyName': companyName,
        'imageUrl': imageUrl,
        'internalNotes': internalNotes,
        'favorite': favorite,
        'variantCount': variantCount,
        'active': active,
      };
}
