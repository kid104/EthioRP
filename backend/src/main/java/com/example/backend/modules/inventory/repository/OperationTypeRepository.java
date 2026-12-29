package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.OperationType;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface OperationTypeRepository extends JpaRepository<OperationType, Long> {
    List<OperationType> findByActiveTrueOrderByNameAsc();
    List<OperationType> findByActiveFalseOrderByNameAsc();
}
