package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.StockMoveLine;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface StockMoveLineRepository extends JpaRepository<StockMoveLine, Long> {

    @Query("""
        SELECT ml FROM StockMoveLine ml
        JOIN FETCH ml.product p
        LEFT JOIN FETCH ml.sourceLocation
        LEFT JOIN FETCH ml.destinationLocation
        WHERE (:productId IS NULL OR p.id = :productId)
        ORDER BY ml.recordedAt DESC, ml.id DESC
    """)
    List<StockMoveLine> findHistory(@Param("productId") Long productId);
}
