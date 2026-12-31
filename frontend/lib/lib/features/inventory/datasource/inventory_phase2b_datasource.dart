import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../models/transfer_models.dart';

class InventoryPhase2bDatasource {
  String get _base => '${ApiConfig.baseUrl}/api/inventory';

  Future<List<OperationTypeModel>> fetchOperationTypes({bool archived = false}) async {
    final res = await http.get(Uri.parse('$_base/operation-types?archived=$archived'));
    if (res.statusCode != 200) throw Exception('Failed to load operation types (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => OperationTypeModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<OperationTypeModel> saveOperationType(OperationTypeModel ot) async {
    final uri = ot.id == null
        ? Uri.parse('$_base/operation-types')
        : Uri.parse('$_base/operation-types/${ot.id}');
    final res = ot.id == null
        ? await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(ot.toJson()))
        : await http.put(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(ot.toJson()));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save operation type (${res.statusCode})');
    }
    return OperationTypeModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<OperationOverviewCardModel>> fetchOverview() async {
    final res = await http.get(Uri.parse('$_base/transfers/overview'));
    if (res.statusCode != 200) throw Exception('Failed to load overview (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => OperationOverviewCardModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<StockTransferModel>> fetchTransfers({int? operationTypeId, String? state}) async {
    final params = <String, String>{};
    if (operationTypeId != null) params['operationTypeId'] = '$operationTypeId';
    if (state != null && state.isNotEmpty) params['state'] = state;
    final uri = Uri.parse('$_base/transfers').replace(queryParameters: params.isEmpty ? null : params);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to load transfers (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => StockTransferModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<StockTransferModel> saveTransfer(StockTransferModel t) async {
    final uri = t.id == null
        ? Uri.parse('$_base/transfers')
        : Uri.parse('$_base/transfers/${t.id}');
    final res = t.id == null
        ? await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(t.toJson()))
        : await http.put(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(t.toJson()));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save transfer (${res.statusCode})');
    }
    return StockTransferModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> validateTransfer(int id, {bool? createBackorder}) async {
    final uri = Uri.parse('$_base/transfers/$id/validate').replace(
      queryParameters: createBackorder == null ? null : {'createBackorder': '$createBackorder'},
    );
    final res = await http.post(uri);
    if (res.statusCode != 200) throw Exception('Validation failed (${res.statusCode})');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<StockMoveLineModel>> fetchMoveHistory({int? productId}) async {
    final uri = Uri.parse('$_base/transfers/history').replace(
      queryParameters: productId == null ? null : {'productId': '$productId'},
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to load moves history (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => StockMoveLineModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
