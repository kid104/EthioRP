package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="pos_orders")
public class PosOrder {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="receipt_number", nullable=false, length=60)
 private String receiptNumber;
 @Column(name="session_id")
 private Long sessionId;
 @Column(name="customer_name", length=180)
 private String customerName;
 @Column(name="state", length=24)
 private String state = "DRAFT";
 @Column(name="payment_method", length=40)
 private String paymentMethod;
 @Column(name="total_amount", precision=14, scale=2)
 private BigDecimal totalAmount = BigDecimal.ZERO;
 @Column(name="paid_at")
 private LocalDateTime paidAt;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getReceiptNumber(){return receiptNumber;} public void setReceiptNumber(String v){receiptNumber=v;}
 public Long getSessionId(){return sessionId;} public void setSessionId(Long v){sessionId=v;}
 public String getCustomerName(){return customerName;} public void setCustomerName(String v){customerName=v;}
 public String getState(){return state;} public void setState(String v){state=v;}
 public String getPaymentMethod(){return paymentMethod;} public void setPaymentMethod(String v){paymentMethod=v;}
 public BigDecimal getTotalAmount(){return totalAmount;} public void setTotalAmount(BigDecimal v){totalAmount=v;}
 public LocalDateTime getPaidAt(){return paidAt;} public void setPaidAt(LocalDateTime v){paidAt=v;}
}
