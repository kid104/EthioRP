import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../models/purchase_models.dart';

class PurchaseDatasource {
  String get _base => '${ApiConfig.baseUrl}/api/purchase';

  Future<List<PurchaseOrderModel>> fetchOrders({
    bool ordersOnly = false,
    String? query,
  }) async {
    final params = <String, String>{'ordersOnly': '$ordersOnly'};
    if (query != null && query.trim().isNotEmpty) params['query'] = query.trim();
    final uri = Uri.parse('$_base/orders').replace(queryParameters: params);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to load orders (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => PurchaseOrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PurchaseKpiModel> fetchKpis() async {
    final res = await http.get(Uri.parse('$_base/kpis'));
    if (res.statusCode != 200) throw Exception('Failed to load KPIs (${res.statusCode})');
    return PurchaseKpiModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<PurchaseOrderModel> saveOrder(PurchaseOrderModel order) async {
    final uri = order.id == null
        ? Uri.parse('$_base/orders')
        : Uri.parse('$_base/orders/${order.id}');
    final res = order.id == null
        ? await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(order.toJson()))
        : await http.put(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(order.toJson()));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save order (${res.statusCode})');
    }
    return PurchaseOrderModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<PurchaseOrderModel> sendRfq(int id) async {
    final res = await http.put(Uri.parse('$_base/orders/$id/send-rfq'));
    if (res.statusCode != 200) throw Exception('Failed to send RFQ (${res.statusCode})');
    return PurchaseOrderModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<PurchaseOrderModel> confirmOrder(int id) async {
    final res = await http.put(Uri.parse('$_base/orders/$id/confirm'));
    if (res.statusCode != 200) throw Exception('Failed to confirm order (${res.statusCode})');
    return PurchaseOrderModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<PurchaseOrderModel> cancelOrder(int id) async {
    final res = await http.put(Uri.parse('$_base/orders/$id/cancel'));
    if (res.statusCode != 200) throw Exception('Failed to cancel order (${res.statusCode})');
    return PurchaseOrderModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<PurchaseOrderModel> resetToDraft(int id) async {
    final res = await http.put(Uri.parse('$_base/orders/$id/reset-draft'));
    if (res.statusCode != 200) throw Exception('Failed to reset order (${res.statusCode})');
    return PurchaseOrderModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<PurchaseOrderModel> toggleFavorite(int id) async {
    final res = await http.put(Uri.parse('$_base/orders/$id/favorite'));
    if (res.statusCode != 200) throw Exception('Failed to toggle favorite (${res.statusCode})');
    return PurchaseOrderModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteOrder(int id) async {
    final res = await http.delete(Uri.parse('$_base/orders/$id'));
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Failed to delete order (${res.statusCode})');
    }
  }

  Future<List<VendorPricelistModel>> fetchPricelists() async {
    final res = await http.get(Uri.parse('$_base/pricelists'));
    if (res.statusCode != 200) throw Exception('Failed to load pricelists (${res.statusCode})');
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => VendorPricelistModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<VendorPricelistModel> savePricelist(VendorPricelistModel vp) async {
    final res = await http.post(
      Uri.parse('$_base/pricelists'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(vp.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to save pricelist (${res.statusCode})');
    }
    return VendorPricelistModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deletePricelist(int id) async {
    final res = await http.delete(Uri.parse('$_base/pricelists/$id'));
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Failed to delete pricelist (${res.statusCode})');
    }
  }
}
