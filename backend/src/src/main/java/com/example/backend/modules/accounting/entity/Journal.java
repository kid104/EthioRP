package com.example.backend.modules.accounting.entity;
import jakarta.persistence.*;
@Entity @Table(name="accounting_journals",uniqueConstraints=@UniqueConstraint(columnNames="code"))
public class Journal {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(nullable=false,length=140) private String name;
 @Column(nullable=false,length=12) private String code;
 @Column(nullable=false,length=20) private String type;
 @ManyToOne(fetch=FetchType.EAGER) @JoinColumn(name="default_account_id") private Account defaultAccount;
 @Column(nullable=false) private boolean active=true;
 public Long getId(){return id;} public String getName(){return name;} public void setName(String v){name=v;}
 public String getCode(){return code;} public void setCode(String v){code=v;}
 public String getType(){return type;} public void setType(String v){type=v;}
 public Account getDefaultAccount(){return defaultAccount;} public void setDefaultAccount(Account v){defaultAccount=v;}
 public boolean isActive(){return active;} public void setActive(boolean v){active=v;}
}
