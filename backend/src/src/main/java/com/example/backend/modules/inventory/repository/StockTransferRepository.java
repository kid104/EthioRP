package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.StockTransfer;
import com.example.backend.modules.inventory.entity.TransferState;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface StockTransferRepository extends JpaRepository<StockTransfer, Long> {

    @Query("""
        SELECT DISTINCT t FROM StockTransfer t
        LEFT JOIN FETCH t.moves m
        LEFT JOIN FETCH m.product
        WHERE (:operationTypeId IS NULL OR t.operationType.id = :operationTypeId)
          AND (:state IS NULL OR t.state = :state)
        ORDER BY t.id DESC
    """)
    List<StockTransfer> findFiltered(
        @Param("operationTypeId") Long operationTypeId,
        @Param("state") TransferState state
    );

    long countByOperationTypeIdAndStateIn(Long operationTypeId, List<TransferState> states);
    long countByOperationTypeId(Long operationTypeId);
}
