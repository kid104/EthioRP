package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="sales_orders")
public class SalesOrder {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="number", nullable=false, length=40)
 private String number;
 @Column(name="customer_id")
 private Long customerId;
 @Column(name="customer_name", length=180)
 private String customerName;
 @Column(name="state", length=30)
 private String state = "DRAFT";
 @Column(name="order_date")
 private LocalDate orderDate;
 @Column(name="validity_date")
 private LocalDate validityDate;
 @Column(name="currency", length=3)
 private String currency = "ETB";
 @Column(name="untaxed_amount", precision=14, scale=2)
 private BigDecimal untaxedAmount = BigDecimal.ZERO;
 @Column(name="tax_amount", precision=14, scale=2)
 private BigDecimal taxAmount = BigDecimal.ZERO;
 @Column(name="total_amount", precision=14, scale=2)
 private BigDecimal totalAmount = BigDecimal.ZERO;
 @Column(name="order_lines_json", columnDefinition="TEXT")
 private String orderLinesJson;
 @Column(name="notes", columnDefinition="TEXT")
 private String notes;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getNumber(){return number;} public void setNumber(String v){number=v;}
 public Long getCustomerId(){return customerId;} public void setCustomerId(Long v){customerId=v;}
 public String getCustomerName(){return customerName;} public void setCustomerName(String v){customerName=v;}
 public String getState(){return state;} public void setState(String v){state=v;}
 public LocalDate getOrderDate(){return orderDate;} public void setOrderDate(LocalDate v){orderDate=v;}
 public LocalDate getValidityDate(){return validityDate;} public void setValidityDate(LocalDate v){validityDate=v;}
 public String getCurrency(){return currency;} public void setCurrency(String v){currency=v;}
 public BigDecimal getUntaxedAmount(){return untaxedAmount;} public void setUntaxedAmount(BigDecimal v){untaxedAmount=v;}
 public BigDecimal getTaxAmount(){return taxAmount;} public void setTaxAmount(BigDecimal v){taxAmount=v;}
 public BigDecimal getTotalAmount(){return totalAmount;} public void setTotalAmount(BigDecimal v){totalAmount=v;}
 public String getOrderLinesJson(){return orderLinesJson;} public void setOrderLinesJson(String v){orderLinesJson=v;}
 public String getNotes(){return notes;} public void setNotes(String v){notes=v;}
}
