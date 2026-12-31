import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../models/warehouse_models.dart';

class InventoryPhase2aDatasource {
  String get _base => '${ApiConfig.baseUrl}/api/inventory';

  // Warehouses
  Future<List<WarehouseModel>> fetchWarehouses({bool archived = false}) async {
    final res = await http.get(Uri.parse('$_base/warehouses?archived=$archived'));
    if (res.statusCode != 200) throw Exception('Failed to load warehouses (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => WarehouseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<WarehouseModel> saveWarehouse(WarehouseModel w) async {
    final uri = w.id == null
        ? Uri.parse('$_base/warehouses')
        : Uri.parse('$_base/warehouses/${w.id}');
    final res = w.id == null
        ? await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(w.toJson()))
        : await http.put(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(w.toJson()));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save warehouse (${res.statusCode})');
    }
    return WarehouseModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<WarehouseModel> setWarehouseActive(int id, bool active) async {
    final action = active ? 'restore' : 'archive';
    final res = await http.put(Uri.parse('$_base/warehouses/$id/$action'));
    if (res.statusCode != 200) throw Exception('Failed to $action warehouse (${res.statusCode})');
    return WarehouseModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // Locations
  Future<List<StockLocationModel>> fetchLocations({bool archived = false, bool internalOnly = false}) async {
    final res = await http.get(Uri.parse('$_base/locations?archived=$archived&internalOnly=$internalOnly'));
    if (res.statusCode != 200) throw Exception('Failed to load locations (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => StockLocationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<StockLocationModel> saveLocation(StockLocationModel loc) async {
    final uri = loc.id == null
        ? Uri.parse('$_base/locations')
        : Uri.parse('$_base/locations/${loc.id}');
    final res = loc.id == null
        ? await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(loc.toJson()))
        : await http.put(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(loc.toJson()));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save location (${res.statusCode})');
    }
    return StockLocationModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<StockLocationModel> setLocationActive(int id, bool active) async {
    final action = active ? 'restore' : 'archive';
    final res = await http.put(Uri.parse('$_base/locations/$id/$action'));
    if (res.statusCode != 200) throw Exception('Failed to $action location (${res.statusCode})');
    return StockLocationModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // Physical Inventory
  Future<List<StockQuantModel>> fetchPhysicalInventory({int? locationId, int? productId}) async {
    final params = <String, String>{};
    if (locationId != null) params['locationId'] = '$locationId';
    if (productId != null) params['productId'] = '$productId';
    final uri = Uri.parse('$_base/physical-inventory').replace(queryParameters: params.isEmpty ? null : params);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to load physical inventory (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => StockQuantModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<StockQuantModel> adjustStock({
    required int productId,
    required int locationId,
    String? lotNumber,
    required double countedQuantity,
    String? reason,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/physical-inventory/adjust'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'productId': productId,
        'locationId': locationId,
        'lotNumber': lotNumber,
        'countedQuantity': countedQuantity,
        'reason': reason,
      }),
    );
    if (res.statusCode != 200) throw Exception('Stock adjustment failed (${res.statusCode})');
    return StockQuantModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<StockQuantModel> relocateStock({
    required int quantId,
    required int destinationLocationId,
    required double quantity,
    String? reason,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/physical-inventory/relocate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'quantId': quantId,
        'destinationLocationId': destinationLocationId,
        'quantity': quantity,
        'reason': reason,
      }),
    );
    if (res.statusCode != 200) throw Exception('Relocation failed (${res.statusCode})');
    return StockQuantModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}
