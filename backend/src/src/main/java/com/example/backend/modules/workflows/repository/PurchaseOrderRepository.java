package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.PurchaseOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface PurchaseOrderRepository extends JpaRepository<PurchaseOrder,Long> { List<PurchaseOrder> findAllByOrderByIdDesc(); }
