class PurchaseOrderLineModel {
  final int? id;
  final int? productId;
  final String? productName;
  final String lineType; // PRODUCT, SECTION, NOTE
  final String description;
  final double quantity;
  final double receivedQty;
  final double billedQty;
  final double unitPrice;
  final double taxPercent;
  final double subtotal;
  final int sequence;

  const PurchaseOrderLineModel({
    this.id,
    this.productId,
    this.productName,
    this.lineType = 'PRODUCT',
    this.description = '',
    this.quantity = 1,
    this.receivedQty = 0,
    this.billedQty = 0,
    this.unitPrice = 0,
    this.taxPercent = 0,
    this.subtotal = 0,
    this.sequence = 0,
  });

  factory PurchaseOrderLineModel.fromJson(Map<String, dynamic> j) => PurchaseOrderLineModel(
        id: (j['id'] as num?)?.toInt(),
        productId: (j['productId'] as num?)?.toInt(),
        productName: j['productName'] as String?,
        lineType: (j['lineType'] as String?) ?? 'PRODUCT',
        description: (j['description'] as String?) ?? '',
        quantity: (j['quantity'] as num?)?.toDouble() ?? 1,
        receivedQty: (j['receivedQty'] as num?)?.toDouble() ?? 0,
        billedQty: (j['billedQty'] as num?)?.toDouble() ?? 0,
        unitPrice: (j['unitPrice'] as num?)?.toDouble() ?? 0,
        taxPercent: (j['taxPercent'] as num?)?.toDouble() ?? 0,
        subtotal: (j['subtotal'] as num?)?.toDouble() ?? 0,
        sequence: (j['sequence'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'productId': productId,
        'lineType': lineType,
        'description': description,
        'quantity': quantity,
        'receivedQty': receivedQty,
        'billedQty': billedQty,
        'unitPrice': unitPrice,
        'taxPercent': taxPercent,
        'sequence': sequence,
      };
}

class PurchaseOrderModel {
  final int? id;
  final String reference;
  final int? vendorId;
  final String? vendorName;
  final String? vendorRef;
  final String companyName;
  final String buyerName;
  final String state; // RFQ, RFQ_SENT, PURCHASE_ORDER, CANCELLED
  final String billingStatus;
  final DateTime? orderDeadline;
  final DateTime? expectedArrival;
  final DateTime? confirmationDate;
  final bool askConfirmation;
  final bool favorite;
  final String? sourceDocument;
  final int? deliverToOperationTypeId;
  final String? deliverToOperationTypeName;
  final int? deliverToLocationId;
  final String? deliverToLocationName;
  final int? receiptTransferId;
  final String? receiptTransferRef;
  final String? termsAndConditions;
  final double untaxedTotal;
  final double taxTotal;
  final double total;
  final List<PurchaseOrderLineModel> lines;

  const PurchaseOrderModel({
    this.id,
    this.reference = 'New',
    this.vendorId,
    this.vendorName,
    this.vendorRef,
    this.companyName = 'EthioRP',
    this.buyerName = 'Admin',
    this.state = 'RFQ',
    this.billingStatus = 'NOTHING_TO_BILL',
    this.orderDeadline,
    this.expectedArrival,
    this.confirmationDate,
    this.askConfirmation = false,
    this.favorite = false,
    this.sourceDocument,
    this.deliverToOperationTypeId,
    this.deliverToOperationTypeName,
    this.deliverToLocationId,
    this.deliverToLocationName,
    this.receiptTransferId,
    this.receiptTransferRef,
    this.termsAndConditions,
    this.untaxedTotal = 0,
    this.taxTotal = 0,
    this.total = 0,
    this.lines = const [],
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> j) => PurchaseOrderModel(
        id: (j['id'] as num?)?.toInt(),
        reference: (j['reference'] as String?) ?? 'New',
        vendorId: (j['vendorId'] as num?)?.toInt(),
        vendorName: j['vendorName'] as String?,
        vendorRef: j['vendorRef'] as String?,
        companyName: (j['companyName'] as String?) ?? 'EthioRP',
        buyerName: (j['buyerName'] as String?) ?? 'Admin',
        state: (j['state'] as String?) ?? 'RFQ',
        billingStatus: (j['billingStatus'] as String?) ?? 'NOTHING_TO_BILL',
        orderDeadline: j['orderDeadline'] != null ? DateTime.tryParse(j['orderDeadline'].toString()) : null,
        expectedArrival: j['expectedArrival'] != null ? DateTime.tryParse(j['expectedArrival'].toString()) : null,
        confirmationDate: j['confirmationDate'] != null ? DateTime.tryParse(j['confirmationDate'].toString()) : null,
        askConfirmation: (j['askConfirmation'] as bool?) ?? false,
        favorite: (j['favorite'] as bool?) ?? false,
        sourceDocument: j['sourceDocument'] as String?,
        deliverToOperationTypeId: (j['deliverToOperationTypeId'] as num?)?.toInt(),
        deliverToOperationTypeName: j['deliverToOperationTypeName'] as String?,
        deliverToLocationId: (j['deliverToLocationId'] as num?)?.toInt(),
        deliverToLocationName: j['deliverToLocationName'] as String?,
        receiptTransferId: (j['receiptTransferId'] as num?)?.toInt(),
        receiptTransferRef: j['receiptTransferRef'] as String?,
        termsAndConditions: j['termsAndConditions'] as String?,
        untaxedTotal: (j['untaxedTotal'] as num?)?.toDouble() ?? 0,
        taxTotal: (j['taxTotal'] as num?)?.toDouble() ?? 0,
        total: (j['total'] as num?)?.toDouble() ?? 0,
        lines: ((j['lines'] as List<dynamic>?) ?? [])
            .map((e) => PurchaseOrderLineModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'vendorId': vendorId,
        'vendorRef': vendorRef,
        'companyName': companyName,
        'buyerName': buyerName,
        'orderDeadline': orderDeadline?.toUtc().toIso8601String(),
        'expectedArrival': expectedArrival?.toUtc().toIso8601String(),
        'askConfirmation': askConfirmation,
        'favorite': favorite,
        'sourceDocument': sourceDocument,
        'deliverToOperationTypeId': deliverToOperationTypeId,
        'deliverToLocationId': deliverToLocationId,
        'termsAndConditions': termsAndConditions,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class PurchaseKpiModel {
  final int newRfqCount;
  final int rfqSentCount;
  final int lateRfqCount;
  final int notAcknowledgedCount;
  final int lateReceiptCount;
  final double otdPercent;
  final double avgDaysToOrder;

  const PurchaseKpiModel({
    this.newRfqCount = 0,
    this.rfqSentCount = 0,
    this.lateRfqCount = 0,
    this.notAcknowledgedCount = 0,
    this.lateReceiptCount = 0,
    this.otdPercent = 0,
    this.avgDaysToOrder = 0,
  });

  factory PurchaseKpiModel.fromJson(Map<String, dynamic> j) => PurchaseKpiModel(
        newRfqCount: (j['newRfqCount'] as num?)?.toInt() ?? 0,
        rfqSentCount: (j['rfqSentCount'] as num?)?.toInt() ?? 0,
        lateRfqCount: (j['lateRfqCount'] as num?)?.toInt() ?? 0,
        notAcknowledgedCount: (j['notAcknowledgedCount'] as num?)?.toInt() ?? 0,
        lateReceiptCount: (j['lateReceiptCount'] as num?)?.toInt() ?? 0,
        otdPercent: (j['otdPercent'] as num?)?.toDouble() ?? 0,
        avgDaysToOrder: (j['avgDaysToOrder'] as num?)?.toDouble() ?? 0,
      );
}

class VendorPricelistModel {
  final int? id;
  final int vendorId;
  final String vendorName;
  final int productId;
  final String productName;
  final double price;
  final double minQuantity;
  final int deliveryLeadTimeDays;
  final String currency;

  const VendorPricelistModel({
    this.id,
    required this.vendorId,
    this.vendorName = '',
    required this.productId,
    this.productName = '',
    required this.price,
    this.minQuantity = 1,
    this.deliveryLeadTimeDays = 1,
    this.currency = 'ETB',
  });

  factory VendorPricelistModel.fromJson(Map<String, dynamic> j) => VendorPricelistModel(
        id: (j['id'] as num?)?.toInt(),
        vendorId: (j['vendorId'] as num).toInt(),
        vendorName: (j['vendorName'] as String?) ?? '',
        productId: (j['productId'] as num).toInt(),
        productName: (j['productName'] as String?) ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        minQuantity: (j['minQuantity'] as num?)?.toDouble() ?? 1,
        deliveryLeadTimeDays: (j['deliveryLeadTimeDays'] as num?)?.toInt() ?? 1,
        currency: (j['currency'] as String?) ?? 'ETB',
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'vendorId': vendorId,
        'productId': productId,
        'price': price,
        'minQuantity': minQuantity,
        'deliveryLeadTimeDays': deliveryLeadTimeDays,
        'currency': currency,
      };
}
