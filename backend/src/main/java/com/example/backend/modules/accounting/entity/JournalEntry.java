package com.example.backend.modules.accounting.entity;
import jakarta.persistence.*;
import com.fasterxml.jackson.annotation.JsonIgnore;
import java.time.*;
import java.util.*;
@Entity @Table(name="accounting_journal_entries",uniqueConstraints=@UniqueConstraint(columnNames="entry_number"))
public class JournalEntry {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="entry_number",nullable=false,length=40) private String entryNumber;
 @ManyToOne(optional=false,fetch=FetchType.EAGER) @JoinColumn(name="journal_id") private Journal journal;
 @Column(name="entry_date",nullable=false) private LocalDate entryDate;
 @Column(length=100) private String reference;
 @Column(length=500) private String description;
 @Column(nullable=false,length=16) private String status="DRAFT";
 @Column(name="partner_contact_id") private Long partnerContactId;
 @Column(name="source_type",length=40) private String sourceType;
 @Column(name="source_id") private Long sourceId;
 @Column(name="idempotency_key",length=120,unique=true) private String idempotencyKey;
 @JsonIgnore @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="reversal_of_id") private JournalEntry reversalOf;
 @OneToMany(mappedBy="entry",cascade=CascadeType.ALL,orphanRemoval=true,fetch=FetchType.EAGER) private List<JournalEntryLine> lines=new ArrayList<>();
 @Column(name="created_at",nullable=false,updatable=false) private Instant createdAt=Instant.now();
 @Column(name="posted_at") private Instant postedAt;
 public Long getId(){return id;} public String getEntryNumber(){return entryNumber;} public void setEntryNumber(String v){entryNumber=v;}
 public Journal getJournal(){return journal;} public void setJournal(Journal v){journal=v;}
 public LocalDate getEntryDate(){return entryDate;} public void setEntryDate(LocalDate v){entryDate=v;}
 public String getReference(){return reference;} public void setReference(String v){reference=v;}
 public String getDescription(){return description;} public void setDescription(String v){description=v;}
 public String getStatus(){return status;} public void setStatus(String v){status=v;}
 public Long getPartnerContactId(){return partnerContactId;} public void setPartnerContactId(Long v){partnerContactId=v;}
 public String getSourceType(){return sourceType;} public void setSourceType(String v){sourceType=v;}
 public Long getSourceId(){return sourceId;} public void setSourceId(Long v){sourceId=v;}
 public String getIdempotencyKey(){return idempotencyKey;} public void setIdempotencyKey(String v){idempotencyKey=v;}
 public JournalEntry getReversalOf(){return reversalOf;} public void setReversalOf(JournalEntry v){reversalOf=v;}
 public List<JournalEntryLine> getLines(){return lines;}
 public Instant getCreatedAt(){return createdAt;} public Instant getPostedAt(){return postedAt;} public void setPostedAt(Instant v){postedAt=v;}
}
