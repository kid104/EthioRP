package com.example.backend.modules.accounting.service;
import com.example.backend.modules.accounting.entity.*; import com.example.backend.modules.accounting.repository.*; import com.example.backend.modules.accounting.dto.AccountingRequests.*;
import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional;
import java.math.*; import java.time.*; import java.util.*;
@Service
public class AccountingService {
 private final AccountRepository accounts; private final JournalRepository journals; private final JournalEntryRepository entries;
 public AccountingService(AccountRepository a,JournalRepository j,JournalEntryRepository e){accounts=a;journals=j;entries=e;}
 public List<Account> accounts(){return accounts.findAll();}
 public List<Journal> journals(){return journals.findAll();}
 @Transactional public Account saveAccount(AccountRequest r,Long id){
  if(r.code()==null||r.code().isBlank()||r.name()==null||r.name().isBlank())throw new IllegalArgumentException("Account code and name are required.");
  String type=upper(r.type()); if(!Set.of("ASSET","LIABILITY","EQUITY","INCOME","EXPENSE").contains(type))throw new IllegalArgumentException("Unsupported account type.");
  Account a=id==null?new Account():accounts.findById(id).orElseThrow(()->new IllegalArgumentException("Account not found."));
  accounts.findByCode(r.code().trim()).filter(x->!Objects.equals(x.getId(),id)).ifPresent(x->{throw new IllegalArgumentException("Account code already exists.");});
  a.setCode(r.code().trim());a.setName(r.name().trim());a.setType(type);a.setCategory(r.category());a.setCurrency(r.currency()==null||r.currency().isBlank()?"ETB":r.currency().trim().toUpperCase());
  a.setReconcile(Boolean.TRUE.equals(r.reconcile()));a.setActive(r.active()==null||r.active());return accounts.save(a);
 }
 @Transactional public Journal saveJournal(JournalRequest r,Long id){
  if(r.name()==null||r.name().isBlank()||r.code()==null||r.code().isBlank())throw new IllegalArgumentException("Journal name and code are required.");
  String type=upper(r.type());if(!Set.of("GENERAL","SALES","PURCHASE","CASH","BANK","POS").contains(type))throw new IllegalArgumentException("Unsupported journal type.");
  Journal j=id==null?new Journal():journals.findById(id).orElseThrow(()->new IllegalArgumentException("Journal not found."));
  journals.findByCode(r.code().trim()).filter(x->!Objects.equals(x.getId(),id)).ifPresent(x->{throw new IllegalArgumentException("Journal code already exists.");});
  j.setName(r.name().trim());j.setCode(r.code().trim().toUpperCase());j.setType(type);j.setActive(r.active()==null||r.active());
  j.setDefaultAccount(r.defaultAccountId()==null?null:accounts.findById(r.defaultAccountId()).orElseThrow(()->new IllegalArgumentException("Default account not found.")));
  return journals.save(j);
 }
 @Transactional public JournalEntry saveDraft(EntryRequest r,Long id){
  if(r.journalId()==null||r.entryDate()==null||r.lines()==null||r.lines().isEmpty())throw new IllegalArgumentException("Journal, date and entry lines are required.");
  if(r.idempotencyKey()!=null&&!r.idempotencyKey().isBlank()){Optional<JournalEntry> prior=entries.findByIdempotencyKey(r.idempotencyKey());if(prior.isPresent())return prior.get();}
  JournalEntry e=id==null?new JournalEntry():entries.findById(id).orElseThrow(()->new IllegalArgumentException("Entry not found."));
  if(!"DRAFT".equals(e.getStatus()))throw new IllegalStateException("Only draft entries can be edited. Posted entries must be reversed.");
  Journal j=journals.findById(r.journalId()).orElseThrow(()->new IllegalArgumentException("Journal not found."));
  e.setJournal(j);e.setEntryDate(r.entryDate());e.setReference(r.reference());e.setDescription(r.description());e.setPartnerContactId(r.partnerContactId());
  e.setSourceType(r.sourceType());e.setSourceId(r.sourceId());e.setIdempotencyKey(r.idempotencyKey());
  e.getLines().clear();for(LineRequest lr:r.lines()){Account a=accounts.findById(lr.accountId()).orElseThrow(()->new IllegalArgumentException("Account not found: "+lr.accountId()));
   JournalEntryLine line=new JournalEntryLine();line.setEntry(e);line.setAccount(a);line.setDebit(nz(lr.debit()));line.setCredit(nz(lr.credit()));line.setLabel(lr.label());e.getLines().add(line);}
  validateLines(e);if(e.getEntryNumber()==null)e.setEntryNumber("MISC/"+UUID.randomUUID().toString().substring(0,8).toUpperCase(Locale.ROOT));return entries.save(e);
 }
 private void validateLines(JournalEntry e){BigDecimal d=BigDecimal.ZERO,c=BigDecimal.ZERO;for(JournalEntryLine l:e.getLines()){if(l.getDebit().signum()<0||l.getCredit().signum()<0)throw new IllegalArgumentException("Debit and credit cannot be negative.");if(l.getDebit().signum()>0&&l.getCredit().signum()>0)throw new IllegalArgumentException("A line cannot contain both debit and credit.");if(l.getDebit().signum()==0&&l.getCredit().signum()==0)throw new IllegalArgumentException("Each line must have a debit or credit.");d=d.add(l.getDebit());c=c.add(l.getCredit());}if(e.getLines().size()<2||d.compareTo(c)!=0||d.signum()<=0)throw new IllegalArgumentException("Entry must have at least two lines and total debits must equal total credits.");}
 @Transactional public JournalEntry post(Long id){JournalEntry e=entries.findById(id).orElseThrow(()->new IllegalArgumentException("Entry not found."));if(!"DRAFT".equals(e.getStatus()))throw new IllegalStateException("Only draft entries can be posted.");validateLines(e);e.setStatus("POSTED");e.setPostedAt(Instant.now());return entries.save(e);}
 @Transactional public JournalEntry reverse(Long id,LocalDate date){JournalEntry original=entries.findById(id).orElseThrow(()->new IllegalArgumentException("Entry not found."));if(!"POSTED".equals(original.getStatus()))throw new IllegalStateException("Only posted entries can be reversed.");
  if(entries.findAll().stream().anyMatch(x->x.getReversalOf()!=null&&Objects.equals(x.getReversalOf().getId(),id)))throw new IllegalStateException("Entry has already been reversed.");
  JournalEntry r=new JournalEntry();r.setEntryNumber("REV/"+original.getEntryNumber());r.setJournal(original.getJournal());r.setEntryDate(date==null?LocalDate.now():date);r.setReference("Reversal of "+original.getEntryNumber());r.setDescription("Reversal: "+original.getDescription());r.setStatus("POSTED");r.setReversalOf(original);r.setPostedAt(Instant.now());
  for(JournalEntryLine ol:original.getLines()){JournalEntryLine l=new JournalEntryLine();l.setEntry(r);l.setAccount(ol.getAccount());l.setDebit(ol.getCredit());l.setCredit(ol.getDebit());l.setLabel("Reversal · "+ol.getLabel());r.getLines().add(l);}
  validateLines(r);return entries.save(r);
 }
 public List<JournalEntry> entries(){return entries.findAllByOrderByEntryDateDescIdDesc();}
 public Map<String,Object> dashboard(){List<JournalEntry> posted=entries.findByStatusOrderByEntryDateDesc("POSTED");BigDecimal income=BigDecimal.ZERO,expense=BigDecimal.ZERO,cash=BigDecimal.ZERO,bank=BigDecimal.ZERO,ar=BigDecimal.ZERO,ap=BigDecimal.ZERO;
  Map<String,BigDecimal> balances=new LinkedHashMap<>();for(JournalEntry e:posted)for(JournalEntryLine l:e.getLines()){Account a=l.getAccount();BigDecimal net=l.getDebit().subtract(l.getCredit());BigDecimal bal=balances.getOrDefault(a.getType(),BigDecimal.ZERO);
   if("ASSET".equals(a.getType())){if(a.getName().toLowerCase().contains("cash"))cash=cash.add(net);if(a.getName().toLowerCase().contains("bank"))bank=bank.add(net);if(a.getName().toLowerCase().contains("receivable"))ar=ar.add(net);}
   if("LIABILITY".equals(a.getType())&&a.getName().toLowerCase().contains("payable"))ap=ap.add(l.getCredit().subtract(l.getDebit()));
   if("INCOME".equals(a.getType()))income=income.add(l.getCredit().subtract(l.getDebit()));
   if("EXPENSE".equals(a.getType()))expense=expense.add(net);
  }
  return Map.of("income",income,"expenses",expense,"netProfit",income.subtract(expense),"cashBalance",cash,"bankBalance",bank,"accountsReceivable",ar,"accountsPayable",ap,"postedEntries",posted.size(),"recentEntries",posted.stream().limit(10).toList());
 }
 public Map<String,Object> trialBalance(){Map<Long,Map<String,Object>> rows=new LinkedHashMap<>();for(JournalEntry e:entries.findByStatusOrderByEntryDateDesc("POSTED"))for(JournalEntryLine l:e.getLines()){Account a=l.getAccount();Map<String,Object> row=rows.computeIfAbsent(a.getId(),k->{Map<String,Object> m=new LinkedHashMap<>();m.put("accountId",a.getId());m.put("code",a.getCode());m.put("name",a.getName());m.put("debit",BigDecimal.ZERO);m.put("credit",BigDecimal.ZERO);return m;});row.put("debit",((BigDecimal)row.get("debit")).add(l.getDebit()));row.put("credit",((BigDecimal)row.get("credit")).add(l.getCredit()));}return Map.of("rows",rows.values());}

 public Map<String,Object> profitAndLoss(LocalDate from,LocalDate to){return accountStatement(Set.of("INCOME","EXPENSE"),from,to);}
 public Map<String,Object> balanceSheet(LocalDate asOf){return accountStatement(Set.of("ASSET","LIABILITY","EQUITY"),null,asOf);}
 public Map<String,Object> generalLedger(Long accountId,LocalDate from,LocalDate to){
  List<Map<String,Object>> rows=new ArrayList<>();BigDecimal debit=BigDecimal.ZERO,credit=BigDecimal.ZERO;
  for(JournalEntry e:entries.findByStatusOrderByEntryDateDesc("POSTED")){if(from!=null&&e.getEntryDate().isBefore(from)||to!=null&&e.getEntryDate().isAfter(to))continue;
   for(JournalEntryLine l:e.getLines())if(accountId==null||Objects.equals(accountId,l.getAccount().getId())){Map<String,Object> row=new LinkedHashMap<>();row.put("date",e.getEntryDate());row.put("entryNumber",e.getEntryNumber());row.put("reference",e.getReference());row.put("accountCode",l.getAccount().getCode());row.put("accountName",l.getAccount().getName());row.put("description",l.getLabel()==null?e.getDescription():l.getLabel());row.put("debit",l.getDebit());row.put("credit",l.getCredit());rows.add(row);debit=debit.add(l.getDebit());credit=credit.add(l.getCredit());}
  }
  return Map.of("rows",rows,"totalDebit",debit,"totalCredit",credit);
 }
 private Map<String,Object> accountStatement(Set<String> types,LocalDate from,LocalDate to){
  Map<String,Map<String,Object>> result=new LinkedHashMap<>();
  for(JournalEntry e:entries.findByStatusOrderByEntryDateDesc("POSTED")){if(from!=null&&e.getEntryDate().isBefore(from)||to!=null&&e.getEntryDate().isAfter(to))continue;
   for(JournalEntryLine l:e.getLines()){Account a=l.getAccount();if(!types.contains(a.getType()))continue;
    Map<String,Object> row=result.computeIfAbsent(a.getId().toString(),k->{Map<String,Object> m=new LinkedHashMap<>();m.put("accountId",a.getId());m.put("code",a.getCode());m.put("name",a.getName());m.put("type",a.getType());m.put("balance",BigDecimal.ZERO);return m;});
    BigDecimal signed=("LIABILITY".equals(a.getType())||"EQUITY".equals(a.getType())||"INCOME".equals(a.getType()))?l.getCredit().subtract(l.getDebit()):l.getDebit().subtract(l.getCredit());
    row.put("balance",((BigDecimal)row.get("balance")).add(signed));
   }
  }
  return Map.of("rows",result.values(),"from",from==null?"":from.toString(),"to",to==null?"":to.toString());
 }
 private static BigDecimal nz(BigDecimal v){return v==null?BigDecimal.ZERO:v;} private static String upper(String v){return v==null?"":v.trim().toUpperCase(Locale.ROOT);}
}
