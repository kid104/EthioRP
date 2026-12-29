package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.Warehouse;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface WarehouseRepository extends JpaRepository<Warehouse, Long> {
    List<Warehouse> findByActiveTrueOrderByNameAsc();
    List<Warehouse> findByActiveFalseOrderByNameAsc();
    boolean existsByShortNameIgnoreCase(String shortName);
}
