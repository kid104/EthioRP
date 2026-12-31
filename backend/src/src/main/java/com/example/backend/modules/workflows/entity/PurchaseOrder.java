package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="purchase_orders")
public class PurchaseOrder {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="number", nullable=false, length=40)
 private String number;
 @Column(name="supplier_id")
 private Long supplierId;
 @Column(name="supplier_name", length=180)
 private String supplierName;
 @Column(name="state", length=30)
 private String state = "DRAFT";
 @Column(name="order_date")
 private LocalDate orderDate;
 @Column(name="expected_date")
 private LocalDate expectedDate;
 @Column(name="currency", length=3)
 private String currency = "ETB";
 @Column(name="untaxed_amount", precision=14, scale=2)
 private BigDecimal untaxedAmount = BigDecimal.ZERO;
 @Column(name="tax_amount", precision=14, scale=2)
 private BigDecimal taxAmount = BigDecimal.ZERO;
 @Column(name="total_amount", precision=14, scale=2)
 private BigDecimal totalAmount = BigDecimal.ZERO;
 @Column(name="receipt_status", length=30)
 private String receiptStatus;
 @Column(name="order_lines_json", columnDefinition="TEXT")
 private String orderLinesJson;
 @Column(name="notes", columnDefinition="TEXT")
 private String notes;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getNumber(){return number;} public void setNumber(String v){number=v;}
 public Long getSupplierId(){return supplierId;} public void setSupplierId(Long v){supplierId=v;}
 public String getSupplierName(){return supplierName;} public void setSupplierName(String v){supplierName=v;}
 public String getState(){return state;} public void setState(String v){state=v;}
 public LocalDate getOrderDate(){return orderDate;} public void setOrderDate(LocalDate v){orderDate=v;}
 public LocalDate getExpectedDate(){return expectedDate;} public void setExpectedDate(LocalDate v){expectedDate=v;}
 public String getCurrency(){return currency;} public void setCurrency(String v){currency=v;}
 public BigDecimal getUntaxedAmount(){return untaxedAmount;} public void setUntaxedAmount(BigDecimal v){untaxedAmount=v;}
 public BigDecimal getTaxAmount(){return taxAmount;} public void setTaxAmount(BigDecimal v){taxAmount=v;}
 public BigDecimal getTotalAmount(){return totalAmount;} public void setTotalAmount(BigDecimal v){totalAmount=v;}
 public String getReceiptStatus(){return receiptStatus;} public void setReceiptStatus(String v){receiptStatus=v;}
 public String getOrderLinesJson(){return orderLinesJson;} public void setOrderLinesJson(String v){orderLinesJson=v;}
 public String getNotes(){return notes;} public void setNotes(String v){notes=v;}
}
