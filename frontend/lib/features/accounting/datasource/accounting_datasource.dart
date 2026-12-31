import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';

class AccountingDatasource {
  String get _base => '${ApiConfig.baseUrl}/api/accounting';
  Future<dynamic> _get(String path) async {
    final r = await http.get(Uri.parse('$_base$path'));
    if (r.statusCode != 200) throw Exception('Accounting request failed (${r.statusCode}): ${r.body}');
    return jsonDecode(r.body);
  }
  Future<dynamic> _send(String method, String path, Map<String,dynamic> body) async {
    final uri=Uri.parse('$_base$path');
    final encoded=jsonEncode(body);
    final r= method=='POST'
      ? await http.post(uri,headers:{'Content-Type':'application/json'},body:encoded)
      : await http.put(uri,headers:{'Content-Type':'application/json'},body:encoded);
    if(r.statusCode<200||r.statusCode>=300) throw Exception('Accounting save failed (${r.statusCode}): ${r.body}');
    return jsonDecode(r.body);
  }
  Future<Map<String,dynamic>> dashboard() async => Map<String,dynamic>.from(await _get('/dashboard'));
  Future<List<dynamic>> accounts() async => List<dynamic>.from(await _get('/accounts'));
  Future<List<dynamic>> journals() async => List<dynamic>.from(await _get('/journals'));
  Future<List<dynamic>> entries() async => List<dynamic>.from(await _get('/entries'));
  Future<Map<String,dynamic>> trialBalance() async => Map<String,dynamic>.from(await _get('/reports/trial-balance'));
  Future<Map<String,dynamic>> profitAndLoss() async => Map<String,dynamic>.from(await _get('/reports/profit-and-loss'));
  Future<Map<String,dynamic>> balanceSheet() async => Map<String,dynamic>.from(await _get('/reports/balance-sheet'));
  Future<Map<String,dynamic>> generalLedger() async => Map<String,dynamic>.from(await _get('/reports/general-ledger'));
  Future<void> saveAccount(Map<String,dynamic> v,[int? id]) async => _send(id==null?'POST':'PUT',id==null?'/accounts':'/accounts/$id',v);
  Future<void> saveJournal(Map<String,dynamic> v,[int? id]) async => _send(id==null?'POST':'PUT',id==null?'/journals':'/journals/$id',v);
  Future<void> saveEntry(Map<String,dynamic> v) async => _send('POST','/entries',v);
  Future<void> postEntry(int id) async {final r=await http.post(Uri.parse('$_base/entries/$id/post'));if(r.statusCode!=200)throw Exception('Posting failed (${r.statusCode}): ${r.body}');}
  Future<void> reverseEntry(int id) async {final r=await http.post(Uri.parse('$_base/entries/$id/reverse'),headers:{'Content-Type':'application/json'},body:jsonEncode({'date':DateTime.now().toIso8601String().substring(0,10)}));if(r.statusCode!=200)throw Exception('Reversal failed (${r.statusCode}): ${r.body}');}
}
