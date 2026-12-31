class ErpRecord {
  final int? id; final String name; final String? reference; final String? partnerName;
  final String status; final double amount; final String currency; final String? description;
  final String? metadataJson; final String? dueDate;
  const ErpRecord({this.id, required this.name, this.reference, this.partnerName, this.status='DRAFT', this.amount=0, this.currency='ETB', this.description, this.metadataJson, this.dueDate});
  factory ErpRecord.fromJson(Map<String,dynamic> j)=>ErpRecord(id:(j['id'] as num?)?.toInt(),name:j['name'] as String? ?? '',reference:j['reference'] as String?,partnerName:j['partnerName'] as String?,status:j['status'] as String? ?? 'DRAFT',amount:(j['amount'] as num?)?.toDouble() ?? 0,currency:j['currency'] as String? ?? 'ETB',description:j['description'] as String?,metadataJson:j['metadataJson'] as String?,dueDate:j['dueDate'] as String?);
  Map<String,dynamic> toJson()=>{'name':name,'reference':reference,'partnerName':partnerName,'status':status,'amount':amount,'currency':currency,'description':description,'metadataJson':metadataJson,'dueDate':dueDate};
}
