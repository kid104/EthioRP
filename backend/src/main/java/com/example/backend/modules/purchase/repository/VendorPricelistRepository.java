package com.example.backend.modules.purchase.repository;

import com.example.backend.modules.purchase.entity.VendorPricelist;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

public interface VendorPricelistRepository extends JpaRepository<VendorPricelist, Long> {

    @Query("""
        SELECT v FROM VendorPricelist v
        JOIN FETCH v.vendor
        JOIN FETCH v.product
        ORDER BY v.id DESC
    """)
    List<VendorPricelist> findAllWithDetails();

    @Query("""
        SELECT v FROM VendorPricelist v
        JOIN FETCH v.vendor
        JOIN FETCH v.product
        WHERE v.vendor.id = :vendorId AND v.product.id = :productId
        ORDER BY v.minQuantity ASC
    """)
    List<VendorPricelist> findByVendorAndProduct(
        @Param("vendorId") Long vendorId,
        @Param("productId") Long productId
    );

    Optional<VendorPricelist> findFirstByProductIdOrderByPriceAsc(Long productId);
}
