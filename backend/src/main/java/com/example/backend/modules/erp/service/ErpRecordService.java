package com.example.backend.modules.erp.service;
import com.example.backend.modules.erp.dto.ErpRecordRequest;
import com.example.backend.modules.erp.entity.ErpRecord;
import com.example.backend.modules.erp.repository.ErpRecordRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.util.*;

@Service
public class ErpRecordService {
 private static final Set<String> MODULES=Set.of("crm","sales","purchase","invoicing","accounting","point_of_sale","expenses","manufacturing","quality","reports","settings","users_roles");
 private final ErpRecordRepository repo;
 public ErpRecordService(ErpRecordRepository repo){this.repo=repo;}
 private String key(String raw){String k=raw==null?"":raw.trim().toLowerCase(Locale.ROOT); if(!MODULES.contains(k)) throw new IllegalArgumentException("Unsupported ERP module: "+k); return k;}
 public List<ErpRecord> list(String module,String q){String k=key(module); return q==null||q.isBlank()?repo.findByModuleKeyOrderByUpdatedAtDesc(k):repo.findByModuleKeyAndNameContainingIgnoreCaseOrderByUpdatedAtDesc(k,q.trim());}
 public Optional<ErpRecord> get(String module,Long id){return repo.findById(id).filter(r->r.getModuleKey().equals(key(module)));}
 @Transactional public ErpRecord create(String module,ErpRecordRequest req){ErpRecord r=new ErpRecord();r.setModuleKey(key(module));apply(r,req);return repo.save(r);}
 @Transactional public Optional<ErpRecord> update(String module,Long id,ErpRecordRequest req){return get(module,id).map(r->{apply(r,req);return repo.save(r);});}
 private void apply(ErpRecord r,ErpRecordRequest x){r.setName(x.name().trim());r.setReference(x.reference());r.setPartnerName(x.partnerName());r.setStatus(x.status()==null||x.status().isBlank()?"DRAFT":x.status().trim().toUpperCase(Locale.ROOT));r.setAmount(x.amount()==null?BigDecimal.ZERO:x.amount());r.setCurrency(x.currency()==null||x.currency().isBlank()?"ETB":x.currency().toUpperCase(Locale.ROOT));r.setDescription(x.description());r.setMetadataJson(x.metadataJson());r.setDueDate(x.dueDate());}
 @Transactional public Optional<ErpRecord> changeStatus(String module,Long id,String status){if(status==null||status.isBlank())throw new IllegalArgumentException("Status is required");return get(module,id).map(r->{r.setStatus(status.trim().toUpperCase(Locale.ROOT));return repo.save(r);});}
 @Transactional public boolean delete(String module,Long id){return get(module,id).map(r->{repo.delete(r);return true;}).orElse(false);}
 public Map<String,Object> summary(String module){List<ErpRecord> rows=list(module,null);BigDecimal total=rows.stream().map(ErpRecord::getAmount).filter(Objects::nonNull).reduce(BigDecimal.ZERO,BigDecimal::add);Map<String,Long> statuses=new LinkedHashMap<>();rows.forEach(r->statuses.merge(r.getStatus(),1L,Long::sum));return Map.of("module",key(module),"count",rows.size(),"amountTotal",total,"statuses",statuses);}
}
