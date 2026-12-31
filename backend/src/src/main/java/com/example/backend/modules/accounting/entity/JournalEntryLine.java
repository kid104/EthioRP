package com.example.backend.modules.accounting.entity;
import jakarta.persistence.*;
import com.fasterxml.jackson.annotation.JsonIgnore;
import java.math.BigDecimal;
@Entity @Table(name="accounting_journal_entry_lines")
public class JournalEntryLine {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @JsonIgnore @ManyToOne(optional=false,fetch=FetchType.LAZY) @JoinColumn(name="entry_id") private JournalEntry entry;
 @ManyToOne(optional=false,fetch=FetchType.EAGER) @JoinColumn(name="account_id") private Account account;
 @Column(nullable=false,precision=19,scale=4) private BigDecimal debit=BigDecimal.ZERO;
 @Column(nullable=false,precision=19,scale=4) private BigDecimal credit=BigDecimal.ZERO;
 @Column(length=250) private String label;
 public Long getId(){return id;} public JournalEntry getEntry(){return entry;} public void setEntry(JournalEntry v){entry=v;}
 public Account getAccount(){return account;} public void setAccount(Account v){account=v;}
 public BigDecimal getDebit(){return debit;} public void setDebit(BigDecimal v){debit=v;}
 public BigDecimal getCredit(){return credit;} public void setCredit(BigDecimal v){credit=v;}
 public String getLabel(){return label;} public void setLabel(String v){label=v;}
}
