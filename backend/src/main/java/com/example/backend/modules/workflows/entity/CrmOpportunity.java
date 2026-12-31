package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="crm_opportunities")
public class CrmOpportunity {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="name", nullable=false, length=180)
 private String name;
 @Column(name="contact_id")
 private Long contactId;
 @Column(name="contact_name", length=180)
 private String contactName;
 @Column(name="email", length=180)
 private String email;
 @Column(name="phone", length=60)
 private String phone;
 @Column(name="stage", length=40)
 private String stage = "NEW";
 @Column(name="probability")
 private Integer probability;
 @Column(name="expected_revenue", precision=14, scale=2)
 private BigDecimal expectedRevenue = BigDecimal.ZERO;
 @Column(name="expected_closing_date")
 private LocalDate expectedClosingDate;
 @Column(name="salesperson", length=120)
 private String salesperson;
 @Column(name="next_activity", length=120)
 private String nextActivity;
 @Column(name="lost_reason", length=255)
 private String lostReason;
 @Column(name="notes", columnDefinition="TEXT")
 private String notes;
 @PrePersist void prePersist(){ }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getName(){return name;} public void setName(String v){name=v;}
 public Long getContactId(){return contactId;} public void setContactId(Long v){contactId=v;}
 public String getContactName(){return contactName;} public void setContactName(String v){contactName=v;}
 public String getEmail(){return email;} public void setEmail(String v){email=v;}
 public String getPhone(){return phone;} public void setPhone(String v){phone=v;}
 public String getStage(){return stage;} public void setStage(String v){stage=v;}
 public Integer getProbability(){return probability;} public void setProbability(Integer v){probability=v;}
 public BigDecimal getExpectedRevenue(){return expectedRevenue;} public void setExpectedRevenue(BigDecimal v){expectedRevenue=v;}
 public LocalDate getExpectedClosingDate(){return expectedClosingDate;} public void setExpectedClosingDate(LocalDate v){expectedClosingDate=v;}
 public String getSalesperson(){return salesperson;} public void setSalesperson(String v){salesperson=v;}
 public String getNextActivity(){return nextActivity;} public void setNextActivity(String v){nextActivity=v;}
 public String getLostReason(){return lostReason;} public void setLostReason(String v){lostReason=v;}
 public String getNotes(){return notes;} public void setNotes(String v){notes=v;}
}
