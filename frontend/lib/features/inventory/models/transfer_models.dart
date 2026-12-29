class OperationTypeModel {
  final int? id;
  final String name;
  final String code; // INCOMING, OUTGOING, INTERNAL, MANUFACTURING
  final String sequencePrefix;
  final int? warehouseId;
  final String? warehouseName;
  final int? defaultSourceLocationId;
  final String? defaultSourceLocationName;
  final int? defaultDestinationLocationId;
  final String? defaultDestinationLocationName;
  final String backorderPolicy; // ASK, ALWAYS, NEVER
  final String reservationMethod; // AT_CONFIRMATION, MANUAL, BEFORE_SCHEDULED_DATE
  final bool active;

  const OperationTypeModel({
    this.id,
    required this.name,
    this.code = 'INCOMING',
    this.sequencePrefix = 'WH/IN',
    this.warehouseId,
    this.warehouseName,
    this.defaultSourceLocationId,
    this.defaultSourceLocationName,
    this.defaultDestinationLocationId,
    this.defaultDestinationLocationName,
    this.backorderPolicy = 'ASK',
    this.reservationMethod = 'AT_CONFIRMATION',
    this.active = true,
  });

  factory OperationTypeModel.fromJson(Map<String, dynamic> json) => OperationTypeModel(
        id: (json['id'] as num?)?.toInt(),
        name: (json['name'] as String?) ?? '',
        code: (json['code'] as String?) ?? 'INCOMING',
        sequencePrefix: (json['sequencePrefix'] as String?) ?? 'WH/IN',
        warehouseId: (json['warehouseId'] as num?)?.toInt(),
        warehouseName: json['warehouseName'] as String?,
        defaultSourceLocationId: (json['defaultSourceLocationId'] as num?)?.toInt(),
        defaultSourceLocationName: json['defaultSourceLocationName'] as String?,
        defaultDestinationLocationId: (json['defaultDestinationLocationId'] as num?)?.toInt(),
        defaultDestinationLocationName: json['defaultDestinationLocationName'] as String?,
        backorderPolicy: (json['backorderPolicy'] as String?) ?? 'ASK',
        reservationMethod: (json['reservationMethod'] as String?) ?? 'AT_CONFIRMATION',
        active: (json['active'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'code': code,
        'sequencePrefix': sequencePrefix,
        'warehouseId': warehouseId,
        'defaultSourceLocationId': defaultSourceLocationId,
        'defaultDestinationLocationId': defaultDestinationLocationId,
        'backorderPolicy': backorderPolicy,
        'reservationMethod': reservationMethod,
        'active': active,
      };
}

class StockMoveModel {
  final int? id;
  final int productId;
  final String productName;
  final String? trackingMethod;
  final double demandQuantity;
  final double doneQuantity;
  final String? lotNumber;
  final String state;

  const StockMoveModel({
    this.id,
    required this.productId,
    this.productName = '',
    this.trackingMethod,
    required this.demandQuantity,
    required this.doneQuantity,
    this.lotNumber,
    this.state = 'READY',
  });

  factory StockMoveModel.fromJson(Map<String, dynamic> json) => StockMoveModel(
        id: (json['id'] as num?)?.toInt(),
        productId: (json['productId'] as num).toInt(),
        productName: (json['productName'] as String?) ?? '',
        trackingMethod: json['trackingMethod'] as String?,
        demandQuantity: (json['demandQuantity'] as num?)?.toDouble() ?? 0,
        doneQuantity: (json['doneQuantity'] as num?)?.toDouble() ?? 0,
        lotNumber: json['lotNumber'] as String?,
        state: (json['state'] as String?) ?? 'READY',
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'productId': productId,
        'demandQuantity': demandQuantity,
        'doneQuantity': doneQuantity,
        'lotNumber': lotNumber,
      };
}

class StockTransferModel {
  final int? id;
  final String reference;
  final int operationTypeId;
  final String operationTypeName;
  final String operationCode;
  final String backorderPolicy;
  final int? sourceLocationId;
  final String? sourceLocationName;
  final int? destinationLocationId;
  final String? destinationLocationName;
  final String? partnerName;
  final String? sourceDocument;
  final String state;
  final String? scheduledDate;
  final String? backorderOfReference;
  final List<StockMoveModel> moves;

  const StockTransferModel({
    this.id,
    this.reference = '',
    required this.operationTypeId,
    this.operationTypeName = '',
    this.operationCode = 'INCOMING',
    this.backorderPolicy = 'ASK',
    this.sourceLocationId,
    this.sourceLocationName,
    this.destinationLocationId,
    this.destinationLocationName,
    this.partnerName,
    this.sourceDocument,
    this.state = 'READY',
    this.scheduledDate,
    this.backorderOfReference,
    this.moves = const [],
  });

  factory StockTransferModel.fromJson(Map<String, dynamic> json) => StockTransferModel(
        id: (json['id'] as num?)?.toInt(),
        reference: (json['reference'] as String?) ?? '',
        operationTypeId: (json['operationTypeId'] as num).toInt(),
        operationTypeName: (json['operationTypeName'] as String?) ?? '',
        operationCode: (json['operationCode'] as String?) ?? 'INCOMING',
        backorderPolicy: (json['backorderPolicy'] as String?) ?? 'ASK',
        sourceLocationId: (json['sourceLocationId'] as num?)?.toInt(),
        sourceLocationName: json['sourceLocationName'] as String?,
        destinationLocationId: (json['destinationLocationId'] as num?)?.toInt(),
        destinationLocationName: json['destinationLocationName'] as String?,
        partnerName: json['partnerName'] as String?,
        sourceDocument: json['sourceDocument'] as String?,
        state: (json['state'] as String?) ?? 'READY',
        scheduledDate: json['scheduledDate'] as String?,
        backorderOfReference: json['backorderOfReference'] as String?,
        moves: (json['moves'] as List<dynamic>? ?? [])
            .map((e) => StockMoveModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'operationTypeId': operationTypeId,
        'sourceLocationId': sourceLocationId,
        'destinationLocationId': destinationLocationId,
        'partnerName': partnerName,
        'sourceDocument': sourceDocument,
        'scheduledDate': scheduledDate,
        'moves': moves.map((m) => m.toJson()).toList(),
      };
}

class OperationOverviewCardModel {
  final int operationTypeId;
  final String name;
  final String code;
  final String? warehouseName;
  final int toProcessCount;
  final int lateCount;
  final int todayCount;
  final int futureCount;

  const OperationOverviewCardModel({
    required this.operationTypeId,
    required this.name,
    required this.code,
    this.warehouseName,
    required this.toProcessCount,
    required this.lateCount,
    required this.todayCount,
    required this.futureCount,
  });

  factory OperationOverviewCardModel.fromJson(Map<String, dynamic> json) => OperationOverviewCardModel(
        operationTypeId: (json['operationTypeId'] as num).toInt(),
        name: (json['name'] as String?) ?? '',
        code: (json['code'] as String?) ?? 'INCOMING',
        warehouseName: json['warehouseName'] as String?,
        toProcessCount: (json['toProcessCount'] as num?)?.toInt() ?? 0,
        lateCount: (json['lateCount'] as num?)?.toInt() ?? 0,
        todayCount: (json['todayCount'] as num?)?.toInt() ?? 0,
        futureCount: (json['futureCount'] as num?)?.toInt() ?? 0,
      );
}

class StockMoveLineModel {
  final int id;
  final String reference;
  final int productId;
  final String productName;
  final String sourceLocationName;
  final String destinationLocationName;
  final String? lotNumber;
  final double quantity;
  final String state;
  final String recordedAt;

  const StockMoveLineModel({
    required this.id,
    required this.reference,
    required this.productId,
    required this.productName,
    required this.sourceLocationName,
    required this.destinationLocationName,
    this.lotNumber,
    required this.quantity,
    required this.state,
    required this.recordedAt,
  });

  factory StockMoveLineModel.fromJson(Map<String, dynamic> json) => StockMoveLineModel(
        id: (json['id'] as num).toInt(),
        reference: (json['reference'] as String?) ?? '',
        productId: (json['productId'] as num).toInt(),
        productName: (json['productName'] as String?) ?? '',
        sourceLocationName: (json['sourceLocationName'] as String?) ?? '',
        destinationLocationName: (json['destinationLocationName'] as String?) ?? '',
        lotNumber: json['lotNumber'] as String?,
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        state: (json['state'] as String?) ?? 'DONE',
        recordedAt: (json['recordedAt'] as String?) ?? '',
      );
}
