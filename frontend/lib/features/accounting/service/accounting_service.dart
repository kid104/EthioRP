import '../datasource/accounting_datasource.dart';
class AccountingService {
  AccountingService._();
  static final _source=AccountingDatasource();
  static Future<Map<String,dynamic>> dashboard()=>_source.dashboard();
  static Future<List<dynamic>> accounts()=>_source.accounts();
  static Future<List<dynamic>> journals()=>_source.journals();
  static Future<List<dynamic>> entries()=>_source.entries();
  static Future<Map<String,dynamic>> trialBalance()=>_source.trialBalance();
  static Future<Map<String,dynamic>> profitAndLoss()=>_source.profitAndLoss();
  static Future<Map<String,dynamic>> balanceSheet()=>_source.balanceSheet();
  static Future<Map<String,dynamic>> generalLedger()=>_source.generalLedger();
  static Future<void> saveAccount(Map<String,dynamic> v,[int? id])=>_source.saveAccount(v,id);
  static Future<void> saveJournal(Map<String,dynamic> v,[int? id])=>_source.saveJournal(v,id);
  static Future<void> saveEntry(Map<String,dynamic> v)=>_source.saveEntry(v);
  static Future<void> postEntry(int id)=>_source.postEntry(id);
  static Future<void> reverseEntry(int id)=>_source.reverseEntry(id);
}
