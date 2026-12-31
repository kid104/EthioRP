package com.example.backend.modules.invoicing.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
@Entity @Table(name="invoicing_documents", indexes={@Index(columnList="document_type,status"),@Index(columnList="partner_id"),@Index(columnList="invoice_date")})
public class Invoice {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="document_number",nullable=false,unique=true,length=50) private String number;
 @Column(name="document_type",nullable=false,length=20) private String type="CUSTOMER_INVOICE";
 @Column(nullable=false,length=20) private String status="DRAFT";
 @Column(name="partner_id",nullable=false) private Long partnerId;
 @Column(name="invoice_date",nullable=false) private LocalDate invoiceDate;
 @Column(name="due_date") private LocalDate dueDate;
 @Column(name="vendor_reference",length=100) private String partnerReference;
 @Column(length=3,nullable=false) private String currency="ETB";
 @Column(precision=19,scale=4,nullable=false) private BigDecimal subtotal=BigDecimal.ZERO;
 @Column(precision=19,scale=4,nullable=false) private BigDecimal taxTotal=BigDecimal.ZERO;
 @Column(precision=19,scale=4,nullable=false) private BigDecimal total=BigDecimal.ZERO;
 @Column(precision=19,scale=4,nullable=false) private BigDecimal amountPaid=BigDecimal.ZERO;
 @Column(name="journal_entry_id") private Long journalEntryId;
 @Column(name="journal_id") private Long journalId;
 @Column(name="control_account_id") private Long controlAccountId;
 @Column(name="counterpart_account_id") private Long counterpartAccountId;
 @Column(name="tax_account_id") private Long taxAccountId;
 @Column(columnDefinition="TEXT") private String notes;
 @OneToMany(mappedBy="invoice",cascade=CascadeType.ALL,orphanRemoval=true,fetch=FetchType.EAGER) private List<InvoiceLine> lines=new ArrayList<>();
 @Column(name="created_at",nullable=false,updatable=false) private Instant createdAt=Instant.now();
 @Column(name="posted_at") private Instant postedAt;
 public Long getId(){return id;} public String getNumber(){return number;} public void setNumber(String v){number=v;}
 public String getType(){return type;} public void setType(String v){type=v;} public String getStatus(){return status;} public void setStatus(String v){status=v;}
 public Long getPartnerId(){return partnerId;} public void setPartnerId(Long v){partnerId=v;} public LocalDate getInvoiceDate(){return invoiceDate;} public void setInvoiceDate(LocalDate v){invoiceDate=v;}
 public LocalDate getDueDate(){return dueDate;} public void setDueDate(LocalDate v){dueDate=v;} public String getPartnerReference(){return partnerReference;} public void setPartnerReference(String v){partnerReference=v;}
 public String getCurrency(){return currency;} public void setCurrency(String v){currency=v;} public BigDecimal getSubtotal(){return subtotal;} public void setSubtotal(BigDecimal v){subtotal=v;}
 public BigDecimal getTaxTotal(){return taxTotal;} public void setTaxTotal(BigDecimal v){taxTotal=v;} public BigDecimal getTotal(){return total;} public void setTotal(BigDecimal v){total=v;}
 public BigDecimal getAmountPaid(){return amountPaid;} public void setAmountPaid(BigDecimal v){amountPaid=v;} public Long getJournalEntryId(){return journalEntryId;} public void setJournalEntryId(Long v){journalEntryId=v;}
 public Long getJournalId(){return journalId;} public void setJournalId(Long v){journalId=v;} public Long getControlAccountId(){return controlAccountId;} public void setControlAccountId(Long v){controlAccountId=v;}
 public Long getCounterpartAccountId(){return counterpartAccountId;} public void setCounterpartAccountId(Long v){counterpartAccountId=v;} public Long getTaxAccountId(){return taxAccountId;} public void setTaxAccountId(Long v){taxAccountId=v;}
 public String getNotes(){return notes;} public void setNotes(String v){notes=v;} public List<InvoiceLine> getLines(){return lines;} public Instant getCreatedAt(){return createdAt;} public Instant getPostedAt(){return postedAt;} public void setPostedAt(Instant v){postedAt=v;}
}
