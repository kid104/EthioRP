package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.ReorderingRule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.util.List;

public interface ReorderingRuleRepository extends JpaRepository<ReorderingRule, Long> {

    @Query("""
        SELECT r FROM ReorderingRule r
        JOIN FETCH r.product p
        LEFT JOIN FETCH r.location l
        WHERE r.active = true
        ORDER BY p.name ASC
    """)
    List<ReorderingRule> findAllActive();

    @Query("""
        SELECT r FROM ReorderingRule r
        JOIN FETCH r.product p
        LEFT JOIN FETCH r.location l
        WHERE r.active = false
        ORDER BY p.name ASC
    """)
    List<ReorderingRule> findAllArchived();
}
