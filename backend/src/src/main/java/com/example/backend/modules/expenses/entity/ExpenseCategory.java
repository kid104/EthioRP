package com.example.backend.modules.expenses.entity;
import jakarta.persistence.*;
@Entity @Table(name="expense_categories",uniqueConstraints=@UniqueConstraint(columnNames="name"))
public class ExpenseCategory {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(nullable=false,length=120) private String name;
 @Column(length=500) private String description;
 @Column(name="expense_account_id") private Long expenseAccountId;
 @Column(name="tax_account_id") private Long taxAccountId;
 @Column(name="default_tax_rate",precision=9,scale=4) private java.math.BigDecimal defaultTaxRate=java.math.BigDecimal.ZERO;
 @Column(nullable=false) private boolean active=true;
 public Long getId(){return id;} public String getName(){return name;} public void setName(String v){name=v;} public String getDescription(){return description;} public void setDescription(String v){description=v;}
 public Long getExpenseAccountId(){return expenseAccountId;} public void setExpenseAccountId(Long v){expenseAccountId=v;} public Long getTaxAccountId(){return taxAccountId;} public void setTaxAccountId(Long v){taxAccountId=v;}
 public java.math.BigDecimal getDefaultTaxRate(){return defaultTaxRate;} public void setDefaultTaxRate(java.math.BigDecimal v){defaultTaxRate=v;} public boolean isActive(){return active;} public void setActive(boolean v){active=v;}
}
