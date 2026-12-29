import '../datasource/erp_records_datasource.dart';
import '../models/erp_record.dart';
class ErpRecordsService { ErpRecordsService._(); static final _ds=ErpRecordsDatasource(); static Future<List<ErpRecord>> list(String m,{String? query})=>_ds.list(m,query:query); static Future<ErpRecord> save(String m,ErpRecord r)=>_ds.save(m,r); static Future<void> setStatus(String m,int id,String s)=>_ds.setStatus(m,id,s); static Future<void> delete(String m,int id)=>_ds.delete(m,id); }
