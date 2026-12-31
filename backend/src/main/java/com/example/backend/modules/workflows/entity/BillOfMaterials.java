package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="bills_of_materials")
public class BillOfMaterials {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="product_id")
 private Long productId;
 @Column(name="product_name", length=180)
 private String productName;
 @Column(name="reference", nullable=false, length=60)
 private String reference;
 @Column(name="quantity", precision=14, scale=2)
 private BigDecimal quantity = BigDecimal.ZERO;
 @Column(name="components_json", columnDefinition="TEXT")
 private String componentsJson;
 @Column(name="active")
 private Boolean active = true;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public Long getProductId(){return productId;} public void setProductId(Long v){productId=v;}
 public String getProductName(){return productName;} public void setProductName(String v){productName=v;}
 public String getReference(){return reference;} public void setReference(String v){reference=v;}
 public BigDecimal getQuantity(){return quantity;} public void setQuantity(BigDecimal v){quantity=v;}
 public String getComponentsJson(){return componentsJson;} public void setComponentsJson(String v){componentsJson=v;}
 public Boolean getActive(){return active;} public void setActive(Boolean v){active=v;}
}
