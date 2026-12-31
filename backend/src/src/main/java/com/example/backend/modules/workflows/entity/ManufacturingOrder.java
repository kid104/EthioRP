package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="manufacturing_orders")
public class ManufacturingOrder {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="number", nullable=false, length=60)
 private String number;
 @Column(name="product_id")
 private Long productId;
 @Column(name="product_name", length=180)
 private String productName;
 @Column(name="bom_id")
 private Long bomId;
 @Column(name="quantity_to_produce", precision=14, scale=2)
 private BigDecimal quantityToProduce = BigDecimal.ZERO;
 @Column(name="quantity_produced", precision=14, scale=2)
 private BigDecimal quantityProduced = BigDecimal.ZERO;
 @Column(name="state", length=30)
 private String state = "DRAFT";
 @Column(name="planned_start")
 private LocalDate plannedStart;
 @Column(name="deadline")
 private LocalDate deadline;
 @Column(name="responsible", length=120)
 private String responsible;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getNumber(){return number;} public void setNumber(String v){number=v;}
 public Long getProductId(){return productId;} public void setProductId(Long v){productId=v;}
 public String getProductName(){return productName;} public void setProductName(String v){productName=v;}
 public Long getBomId(){return bomId;} public void setBomId(Long v){bomId=v;}
 public BigDecimal getQuantityToProduce(){return quantityToProduce;} public void setQuantityToProduce(BigDecimal v){quantityToProduce=v;}
 public BigDecimal getQuantityProduced(){return quantityProduced;} public void setQuantityProduced(BigDecimal v){quantityProduced=v;}
 public String getState(){return state;} public void setState(String v){state=v;}
 public LocalDate getPlannedStart(){return plannedStart;} public void setPlannedStart(LocalDate v){plannedStart=v;}
 public LocalDate getDeadline(){return deadline;} public void setDeadline(LocalDate v){deadline=v;}
 public String getResponsible(){return responsible;} public void setResponsible(String v){responsible=v;}
}
