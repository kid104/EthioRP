package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="pos_sessions")
public class PosSession {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="name", nullable=false, length=80)
 private String name;
 @Column(name="config_name", length=120)
 private String configName;
 @Column(name="state", length=24)
 private String state;
 @Column(name="cashier_name", length=120)
 private String cashierName;
 @Column(name="opening_balance", precision=14, scale=2)
 private BigDecimal openingBalance = BigDecimal.ZERO;
 @Column(name="closing_balance", precision=14, scale=2)
 private BigDecimal closingBalance = BigDecimal.ZERO;
 @Column(name="opened_at")
 private LocalDateTime openedAt;
 @Column(name="closed_at")
 private LocalDateTime closedAt;
 @PrePersist void prePersist(){ if(openedAt==null) openedAt=LocalDateTime.now(); if(state==null) state="OPEN"; }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getName(){return name;} public void setName(String v){name=v;}
 public String getConfigName(){return configName;} public void setConfigName(String v){configName=v;}
 public String getState(){return state;} public void setState(String v){state=v;}
 public String getCashierName(){return cashierName;} public void setCashierName(String v){cashierName=v;}
 public BigDecimal getOpeningBalance(){return openingBalance;} public void setOpeningBalance(BigDecimal v){openingBalance=v;}
 public BigDecimal getClosingBalance(){return closingBalance;} public void setClosingBalance(BigDecimal v){closingBalance=v;}
 public LocalDateTime getOpenedAt(){return openedAt;} public void setOpenedAt(LocalDateTime v){openedAt=v;}
 public LocalDateTime getClosedAt(){return closedAt;} public void setClosedAt(LocalDateTime v){closedAt=v;}
}
