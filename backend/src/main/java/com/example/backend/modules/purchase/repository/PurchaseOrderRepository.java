package com.example.backend.modules.purchase.repository;

import com.example.backend.modules.purchase.entity.PurchaseOrder;
import com.example.backend.modules.purchase.entity.PurchaseOrderState;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

public interface PurchaseOrderRepository extends JpaRepository<PurchaseOrder, Long> {

    @Query("""
        SELECT DISTINCT p FROM PurchaseOrder p
        LEFT JOIN FETCH p.vendor
        LEFT JOIN FETCH p.deliverToOperationType
        LEFT JOIN FETCH p.deliverToLocation
        LEFT JOIN FETCH p.lines l
        LEFT JOIN FETCH l.product
        ORDER BY p.id DESC
    """)
    List<PurchaseOrder> findAllWithDetails();

    @Query("""
        SELECT DISTINCT p FROM PurchaseOrder p
        LEFT JOIN FETCH p.vendor
        LEFT JOIN FETCH p.deliverToOperationType
        LEFT JOIN FETCH p.deliverToLocation
        LEFT JOIN FETCH p.lines l
        LEFT JOIN FETCH l.product
        WHERE p.state = :state
        ORDER BY p.id DESC
    """)
    List<PurchaseOrder> findByStateWithDetails(@Param("state") PurchaseOrderState state);

    @Query("""
        SELECT DISTINCT p FROM PurchaseOrder p
        LEFT JOIN FETCH p.vendor
        LEFT JOIN FETCH p.deliverToOperationType
        LEFT JOIN FETCH p.deliverToLocation
        LEFT JOIN FETCH p.lines l
        LEFT JOIN FETCH l.product
        WHERE p.id = :id
    """)
    Optional<PurchaseOrder> findByIdWithDetails(@Param("id") Long id);

    Optional<PurchaseOrder> findFirstByVendorIdAndStateOrderByIdDesc(Long vendorId, PurchaseOrderState state);
}
