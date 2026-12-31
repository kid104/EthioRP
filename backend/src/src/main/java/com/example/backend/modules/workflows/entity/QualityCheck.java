package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="quality_checks")
public class QualityCheck {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="reference", nullable=false, length=60)
 private String reference;
 @Column(name="product_id")
 private Long productId;
 @Column(name="product_name", length=180)
 private String productName;
 @Column(name="operation", length=120)
 private String operation;
 @Column(name="check_type", length=40)
 private String checkType;
 @Column(name="state", length=24)
 private String state = "READY";
 @Column(name="result", length=24)
 private String result;
 @Column(name="measured_value", precision=14, scale=2)
 private BigDecimal measuredValue = BigDecimal.ZERO;
 @Column(name="tolerance_min", precision=14, scale=2)
 private BigDecimal toleranceMin = BigDecimal.ZERO;
 @Column(name="tolerance_max", precision=14, scale=2)
 private BigDecimal toleranceMax = BigDecimal.ZERO;
 @Column(name="checked_by", length=120)
 private String checkedBy;
 @Column(name="notes", columnDefinition="TEXT")
 private String notes;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getReference(){return reference;} public void setReference(String v){reference=v;}
 public Long getProductId(){return productId;} public void setProductId(Long v){productId=v;}
 public String getProductName(){return productName;} public void setProductName(String v){productName=v;}
 public String getOperation(){return operation;} public void setOperation(String v){operation=v;}
 public String getCheckType(){return checkType;} public void setCheckType(String v){checkType=v;}
 public String getState(){return state;} public void setState(String v){state=v;}
 public String getResult(){return result;} public void setResult(String v){result=v;}
 public BigDecimal getMeasuredValue(){return measuredValue;} public void setMeasuredValue(BigDecimal v){measuredValue=v;}
 public BigDecimal getToleranceMin(){return toleranceMin;} public void setToleranceMin(BigDecimal v){toleranceMin=v;}
 public BigDecimal getToleranceMax(){return toleranceMax;} public void setToleranceMax(BigDecimal v){toleranceMax=v;}
 public String getCheckedBy(){return checkedBy;} public void setCheckedBy(String v){checkedBy=v;}
 public String getNotes(){return notes;} public void setNotes(String v){notes=v;}
}
