package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.LocationType;
import com.example.backend.modules.inventory.entity.StockQuant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public interface StockQuantRepository extends JpaRepository<StockQuant, Long> {

    @Query("""
        SELECT q FROM StockQuant q
        JOIN FETCH q.product p
        JOIN FETCH q.location l
        WHERE p.trackInventory = true
          AND p.productType = 'GOODS'
          AND l.locationType = :type
          AND (:locationId IS NULL OR l.id = :locationId)
          AND (:productId IS NULL OR p.id = :productId)
        ORDER BY l.fullName ASC, p.name ASC
    """)
    List<StockQuant> findPhysicalInventory(
        @Param("type") LocationType type,
        @Param("locationId") Long locationId,
        @Param("productId") Long productId
    );

    Optional<StockQuant> findByProductIdAndLocationIdAndLotNumber(
        Long productId, Long locationId, String lotNumber
    );

    @Query("""
        SELECT COALESCE(SUM(q.quantity), 0)
        FROM StockQuant q
        WHERE q.product.id = :productId
          AND q.location.locationType = com.example.backend.modules.inventory.entity.LocationType.INTERNAL
    """)
    BigDecimal sumInternalQuantityByProductId(@Param("productId") Long productId);
}
