import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../models/replenishment_model.dart';

class InventoryPhase2cDatasource {
  String get _base => '${ApiConfig.baseUrl}/api/inventory/replenishment';

  Future<List<ReorderingRuleModel>> fetchRules({bool archived = false}) async {
    final res = await http.get(Uri.parse('$_base?archived=$archived'));
    if (res.statusCode != 200) throw Exception('Failed to load replenishment rules (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => ReorderingRuleModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ReorderingRuleModel> saveRule(ReorderingRuleModel r) async {
    final uri = r.id == null ? Uri.parse(_base) : Uri.parse('$_base/${r.id}');
    final res = r.id == null
        ? await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(r.toJson()))
        : await http.put(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(r.toJson()));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save reordering rule (${res.statusCode})');
    }
    return ReorderingRuleModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> setActive(int id, bool active) async {
    final action = active ? 'restore' : 'archive';
    final res = await http.put(Uri.parse('$_base/$id/$action'));
    if (res.statusCode != 200) throw Exception('Failed to $action rule (${res.statusCode})');
  }

  Future<Map<String, dynamic>> orderReplenishment(int id, {double? quantity}) async {
    final res = await http.post(
      Uri.parse('$_base/$id/order'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(quantity == null ? {} : {'quantity': quantity}),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception(res.body.isNotEmpty ? res.body : 'Order failed (${res.statusCode})');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
