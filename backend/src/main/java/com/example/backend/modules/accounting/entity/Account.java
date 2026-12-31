package com.example.backend.modules.accounting.entity;
import jakarta.persistence.*;
import java.time.Instant;
@Entity @Table(name="accounting_accounts", uniqueConstraints=@UniqueConstraint(columnNames="code"))
public class Account {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(nullable=false,length=30) private String code;
 @Column(nullable=false,length=160) private String name;
 @Column(nullable=false,length=24) private String type;
 @Column(length=80) private String category;
 @Column(nullable=false,length=3) private String currency="ETB";
 @Column(nullable=false) private boolean reconcile=false;
 @Column(nullable=false) private boolean active=true;
 @Column(nullable=false,updatable=false) private Instant createdAt=Instant.now();
 public Long getId(){return id;} public String getCode(){return code;} public void setCode(String v){code=v;}
 public String getName(){return name;} public void setName(String v){name=v;}
 public String getType(){return type;} public void setType(String v){type=v;}
 public String getCategory(){return category;} public void setCategory(String v){category=v;}
 public String getCurrency(){return currency;} public void setCurrency(String v){currency=v;}
 public boolean isReconcile(){return reconcile;} public void setReconcile(boolean v){reconcile=v;}
 public boolean isActive(){return active;} public void setActive(boolean v){active=v;}
}
