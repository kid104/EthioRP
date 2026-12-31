import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../models/erp_record.dart';
class ErpRecordsDatasource {
  String _url(String module)=>'${ApiConfig.baseUrl}/api/erp/$module';
  Future<List<ErpRecord>> list(String module,{String? query}) async {final uri=Uri.parse(_url(module)).replace(queryParameters:query==null||query.trim().isEmpty?null:{'q':query.trim()});final r=await http.get(uri);if(r.statusCode!=200)throw Exception('Could not load $module (${r.statusCode})');return (jsonDecode(r.body) as List).map((e)=>ErpRecord.fromJson(e as Map<String,dynamic>)).toList();}
  Future<ErpRecord> save(String module,ErpRecord record) async {final editing=record.id!=null;final uri=Uri.parse('${_url(module)}${editing?'/${record.id}':''}');final r=await (editing?http.put(uri,headers:{'Content-Type':'application/json'},body:jsonEncode(record.toJson())):http.post(uri,headers:{'Content-Type':'application/json'},body:jsonEncode(record.toJson())));if(r.statusCode!=200&&r.statusCode!=201)throw Exception('Save failed (${r.statusCode}): ${r.body}');return ErpRecord.fromJson(jsonDecode(r.body) as Map<String,dynamic>);}
  Future<void> setStatus(String module,int id,String status) async {final r=await http.patch(Uri.parse('${_url(module)}/$id/status'),headers:{'Content-Type':'application/json'},body:jsonEncode({'status':status}));if(r.statusCode!=200)throw Exception('Status update failed (${r.statusCode})');}
  Future<void> delete(String module,int id) async {final r=await http.delete(Uri.parse('${_url(module)}/$id'));if(r.statusCode!=204)throw Exception('Delete failed (${r.statusCode})');}
}
