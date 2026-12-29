package com.example.backend.modules.erp.repository;
import com.example.backend.modules.erp.entity.ErpRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface ErpRecordRepository extends JpaRepository<ErpRecord,Long> {
 List<ErpRecord> findByModuleKeyOrderByUpdatedAtDesc(String moduleKey);
 List<ErpRecord> findByModuleKeyAndNameContainingIgnoreCaseOrderByUpdatedAtDesc(String moduleKey,String name);
}
