package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.LocationType;
import com.example.backend.modules.inventory.entity.StockLocation;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface StockLocationRepository extends JpaRepository<StockLocation, Long> {
    List<StockLocation> findByActiveTrueOrderByFullNameAsc();
    List<StockLocation> findByActiveFalseOrderByFullNameAsc();
    List<StockLocation> findByLocationTypeAndActiveTrueOrderByFullNameAsc(LocationType type);
    List<StockLocation> findByWarehouseIdAndActiveTrueOrderByFullNameAsc(Long warehouseId);
}
