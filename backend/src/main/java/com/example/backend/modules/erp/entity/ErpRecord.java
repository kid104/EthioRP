package com.example.backend.modules.erp.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "erp_records", indexes = {
    @Index(name = "idx_erp_records_module", columnList = "module_key"),
    @Index(name = "idx_erp_records_status", columnList = "module_key,status")
})
public class ErpRecord {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @Column(name="module_key", nullable=false, length=40) private String moduleKey;
    @Column(nullable=false, length=180) private String name;
    @Column(length=80) private String reference;
    @Column(length=180) private String partnerName;
    @Column(nullable=false, length=40) private String status = "DRAFT";
    @Column(precision=19, scale=4) private BigDecimal amount = BigDecimal.ZERO;
    @Column(length=10) private String currency = "ETB";
    @Column(columnDefinition="TEXT") private String description;
    @Column(name="metadata_json", columnDefinition="LONGTEXT") private String metadataJson;
    @Column(name="due_date", length=20) private String dueDate;
    @Column(name="created_at", nullable=false, updatable=false) private Instant createdAt = Instant.now();
    @Column(name="updated_at", nullable=false) private Instant updatedAt = Instant.now();
    @PreUpdate void touch(){ updatedAt=Instant.now(); }
    public Long getId(){return id;} public String getModuleKey(){return moduleKey;} public void setModuleKey(String v){moduleKey=v;}
    public String getName(){return name;} public void setName(String v){name=v;} public String getReference(){return reference;} public void setReference(String v){reference=v;}
    public String getPartnerName(){return partnerName;} public void setPartnerName(String v){partnerName=v;} public String getStatus(){return status;} public void setStatus(String v){status=v;}
    public BigDecimal getAmount(){return amount;} public void setAmount(BigDecimal v){amount=v;} public String getCurrency(){return currency;} public void setCurrency(String v){currency=v;}
    public String getDescription(){return description;} public void setDescription(String v){description=v;} public String getMetadataJson(){return metadataJson;} public void setMetadataJson(String v){metadataJson=v;}
    public String getDueDate(){return dueDate;} public void setDueDate(String v){dueDate=v;} public Instant getCreatedAt(){return createdAt;} public Instant getUpdatedAt(){return updatedAt;}
}
