package com.example.backend.modules.expenses.entity;
import jakarta.persistence.*; import java.math.BigDecimal; import java.time.*;
@Entity @Table(name="employee_expenses",indexes={@Index(columnList="employee_id,status"),@Index(columnList="expense_date")})
public class EmployeeExpense {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="employee_id",nullable=false) private Long employeeId;
 @Column(name="category_id",nullable=false) private Long categoryId;
 @Column(nullable=false,length=250) private String description;
 @Column(name="expense_date",nullable=false) private LocalDate expenseDate;
 @Column(nullable=false,precision=19,scale=4) private BigDecimal quantity=BigDecimal.ONE;
 @Column(name="unit_price",nullable=false,precision=19,scale=4) private BigDecimal unitPrice=BigDecimal.ZERO;
 @Column(name="tax_amount",nullable=false,precision=19,scale=4) private BigDecimal taxAmount=BigDecimal.ZERO;
 @Column(nullable=false,precision=19,scale=4) private BigDecimal total=BigDecimal.ZERO;
 @Column(name="payment_method",length=20) private String paymentMethod="EMPLOYEE_PAID";
 @Column(name="vendor_name",length=150) private String vendorName;
 @Column(name="receipt_url",length=1000) private String receiptUrl;
 @Column(length=500) private String notes;
 @Column(nullable=false,length=24) private String status="DRAFT";
 @Column(name="approval_comment",length=1000) private String approvalComment;
 @Column(name="approver_id") private Long approverId;
 @Column(name="approved_at") private Instant approvedAt;
 @Column(name="journal_id") private Long journalId;
 @Column(name="expense_account_id") private Long expenseAccountId;
 @Column(name="payable_account_id") private Long payableAccountId;
 @Column(name="payment_account_id") private Long paymentAccountId;
 @Column(name="journal_entry_id") private Long journalEntryId;
 @Column(name="amount_reimbursed",nullable=false,precision=19,scale=4) private BigDecimal amountReimbursed=BigDecimal.ZERO;
 @Column(name="created_at",nullable=false,updatable=false) private Instant createdAt=Instant.now();
 public Long getId(){return id;} public Long getEmployeeId(){return employeeId;} public void setEmployeeId(Long v){employeeId=v;} public Long getCategoryId(){return categoryId;} public void setCategoryId(Long v){categoryId=v;}
 public String getDescription(){return description;} public void setDescription(String v){description=v;} public LocalDate getExpenseDate(){return expenseDate;} public void setExpenseDate(LocalDate v){expenseDate=v;}
 public BigDecimal getQuantity(){return quantity;} public void setQuantity(BigDecimal v){quantity=v;} public BigDecimal getUnitPrice(){return unitPrice;} public void setUnitPrice(BigDecimal v){unitPrice=v;}
 public BigDecimal getTaxAmount(){return taxAmount;} public void setTaxAmount(BigDecimal v){taxAmount=v;} public BigDecimal getTotal(){return total;} public void setTotal(BigDecimal v){total=v;}
 public String getPaymentMethod(){return paymentMethod;} public void setPaymentMethod(String v){paymentMethod=v;} public String getVendorName(){return vendorName;} public void setVendorName(String v){vendorName=v;}
 public String getReceiptUrl(){return receiptUrl;} public void setReceiptUrl(String v){receiptUrl=v;} public String getNotes(){return notes;} public void setNotes(String v){notes=v;}
 public String getStatus(){return status;} public void setStatus(String v){status=v;} public String getApprovalComment(){return approvalComment;} public void setApprovalComment(String v){approvalComment=v;}
 public Long getApproverId(){return approverId;} public void setApproverId(Long v){approverId=v;} public Instant getApprovedAt(){return approvedAt;} public void setApprovedAt(Instant v){approvedAt=v;}
 public Long getJournalId(){return journalId;} public void setJournalId(Long v){journalId=v;} public Long getExpenseAccountId(){return expenseAccountId;} public void setExpenseAccountId(Long v){expenseAccountId=v;}
 public Long getPayableAccountId(){return payableAccountId;} public void setPayableAccountId(Long v){payableAccountId=v;} public Long getPaymentAccountId(){return paymentAccountId;} public void setPaymentAccountId(Long v){paymentAccountId=v;}
 public Long getJournalEntryId(){return journalEntryId;} public void setJournalEntryId(Long v){journalEntryId=v;} public BigDecimal getAmountReimbursed(){return amountReimbursed;} public void setAmountReimbursed(BigDecimal v){amountReimbursed=v;}
 public Instant getCreatedAt(){return createdAt;}
}
