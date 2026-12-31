package com.example.backend.modules.invoicing.service;
import com.example.backend.modules.invoicing.entity.*; import com.example.backend.modules.invoicing.repository.*; import com.example.backend.modules.invoicing.dto.InvoiceRequest;
import com.example.backend.modules.accounting.service.AccountingService; import com.example.backend.modules.accounting.dto.AccountingRequests.*;
import com.example.backend.modules.accounting.entity.*; import com.example.backend.modules.accounting.repository.*;
import com.example.backend.modules.contacts.repository.ContactRepository;
import org.springframework.stereotype.Service; import org.springframework.transaction.annotation.Transactional;
import java.math.*; import java.time.*; import java.util.*;
@Service public class InvoiceService {
 private final InvoiceRepository docs; private final ContactRepository contacts; private final AccountRepository accounts; private final JournalRepository journals; private final AccountingService accounting;
 public InvoiceService(InvoiceRepository d,ContactRepository c,AccountRepository a,JournalRepository j,AccountingService ac){docs=d;contacts=c;accounts=a;journals=j;accounting=ac;}
 public List<Invoice> list(){return docs.findAllByOrderByInvoiceDateDescIdDesc();}
 public Invoice get(Long id){return docs.findById(id).orElseThrow(()->new IllegalArgumentException("Document not found."));}
 @Transactional public Invoice create(InvoiceRequest r){Invoice d=new Invoice();apply(d,r);d.setNumber((isBill(r.type())?"BILL/":"INV/")+Year.now()+"-"+UUID.randomUUID().toString().substring(0,8).toUpperCase(Locale.ROOT));return docs.save(d);}
 @Transactional public Invoice update(Long id,InvoiceRequest r){Invoice d=get(id);if(!"DRAFT".equals(d.getStatus()))throw new IllegalStateException("Only draft documents can be edited.");apply(d,r);return docs.save(d);}
 private void apply(Invoice d,InvoiceRequest r){
  if(r.partnerId()==null||r.invoiceDate()==null||r.lines()==null||r.lines().isEmpty())throw new IllegalArgumentException("Partner, invoice date and at least one line are required.");
  contacts.findById(r.partnerId()).orElseThrow(()->new IllegalArgumentException("Contact not found."));
  String type=Optional.ofNullable(r.type()).orElse("CUSTOMER_INVOICE").toUpperCase(Locale.ROOT);if(!Set.of("CUSTOMER_INVOICE","VENDOR_BILL","CUSTOMER_CREDIT_NOTE","VENDOR_CREDIT_NOTE").contains(type))throw new IllegalArgumentException("Unsupported document type.");
  d.setType(type);d.setPartnerId(r.partnerId());d.setInvoiceDate(r.invoiceDate());d.setDueDate(r.dueDate());d.setPartnerReference(r.partnerReference());d.setCurrency(r.currency()==null||r.currency().isBlank()?"ETB":r.currency().toUpperCase(Locale.ROOT));d.setNotes(r.notes());d.setJournalId(r.journalId());d.setControlAccountId(r.controlAccountId());d.setCounterpartAccountId(r.counterpartAccountId());d.setTaxAccountId(r.taxAccountId());
  d.getLines().clear();BigDecimal sub=BigDecimal.ZERO,tax=BigDecimal.ZERO;
  for(InvoiceRequest.Line x:r.lines()){BigDecimal q=nz(x.quantity()),p=nz(x.unitPrice()),disc=nz(x.discount()),rate=nz(x.taxRate());if(q.signum()<=0||p.signum()<0||disc.signum()<0||disc.compareTo(new BigDecimal("100"))>0||rate.signum()<0)throw new IllegalArgumentException("Invalid invoice line quantity, price, discount or tax rate.");
   BigDecimal base=q.multiply(p).multiply(BigDecimal.ONE.subtract(disc.divide(new BigDecimal("100"),8,RoundingMode.HALF_UP))).setScale(4,RoundingMode.HALF_UP);BigDecimal tx=base.multiply(rate).divide(new BigDecimal("100"),4,RoundingMode.HALF_UP);
   InvoiceLine l=new InvoiceLine();l.setInvoice(d);l.setProductId(x.productId());l.setDescription(x.description()==null?"":x.description());l.setQuantity(q);l.setUnitPrice(p);l.setDiscount(disc);l.setTaxRate(rate);l.setSubtotal(base);l.setTaxAmount(tx);d.getLines().add(l);sub=sub.add(base);tax=tax.add(tx);
  }d.setSubtotal(sub);d.setTaxTotal(tax);d.setTotal(sub.add(tax));d.setStatus("DRAFT");
 }
 @Transactional public Invoice post(Long id){Invoice d=get(id);if(!"DRAFT".equals(d.getStatus()))throw new IllegalStateException("Only draft documents can be posted.");
  if(d.getJournalId()==null||d.getControlAccountId()==null||d.getCounterpartAccountId()==null)throw new IllegalArgumentException("Select a journal, receivable/payable control account, and revenue/expense account before posting.");
  Journal j=journals.findById(d.getJournalId()).orElseThrow(()->new IllegalArgumentException("Journal not found."));
  Account control=accounts.findById(d.getControlAccountId()).orElseThrow(()->new IllegalArgumentException("Control account not found."));
  Account counter=accounts.findById(d.getCounterpartAccountId()).orElseThrow(()->new IllegalArgumentException("Counterpart account not found."));
  List<LineRequest> lines=new ArrayList<>();boolean customer=!isBill(d.getType());boolean creditNote=d.getType().endsWith("CREDIT_NOTE");BigDecimal total=d.getTotal();
  boolean controlDebit=customer!=creditNote;
  lines.add(new LineRequest(control.getId(),controlDebit?total:BigDecimal.ZERO,controlDebit?BigDecimal.ZERO:total,customer?"Receivable":"Payable"));
  BigDecimal counterAmount=d.getSubtotal();lines.add(new LineRequest(counter.getId(),controlDebit?BigDecimal.ZERO:counterAmount,controlDebit?counterAmount:BigDecimal.ZERO,"Document net amount"));
  if(d.getTaxTotal().signum()>0){if(d.getTaxAccountId()==null)throw new IllegalArgumentException("Tax account is required when document tax is non-zero.");Account tax=accounts.findById(d.getTaxAccountId()).orElseThrow(()->new IllegalArgumentException("Tax account not found."));lines.add(new LineRequest(tax.getId(),controlDebit?BigDecimal.ZERO:d.getTaxTotal(),controlDebit?d.getTaxTotal():BigDecimal.ZERO,"Document tax"));}
  String key="INVOICE_DOC_"+d.getId();JournalEntry e=accounting.saveDraft(new EntryRequest(j.getId(),d.getInvoiceDate(),d.getNumber(),d.getNumber(),d.getPartnerId(),"INVOICING",d.getId(),key,lines),null);accounting.post(e.getId());
  d.setJournalEntryId(e.getId());d.setStatus("POSTED");d.setPostedAt(Instant.now());return docs.save(d);
 }
 public Map<String,Object> dashboard(){List<Invoice> all=list();Map<String,Object> m=new LinkedHashMap<>();m.put("totalDocuments",all.size());for(String s:List.of("DRAFT","POSTED","PAID","PARTIALLY_PAID","OVERDUE","CANCELLED"))m.put(s.toLowerCase(Locale.ROOT),all.stream().filter(x->s.equals(x.getStatus())).count());m.put("totalInvoiced",all.stream().filter(x->"CUSTOMER_INVOICE".equals(x.getType())).map(Invoice::getTotal).reduce(BigDecimal.ZERO,BigDecimal::add));m.put("outstanding",all.stream().map(x->x.getTotal().subtract(x.getAmountPaid())).reduce(BigDecimal.ZERO,BigDecimal::add));m.put("recent",all.stream().limit(10).toList());return m;}
 private static boolean isBill(String t){return "VENDOR_BILL".equals(t)||"VENDOR_CREDIT_NOTE".equals(t);} private static BigDecimal nz(BigDecimal b){return b==null?BigDecimal.ZERO:b;}
}
