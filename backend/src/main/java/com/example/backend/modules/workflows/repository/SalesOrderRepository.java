package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.SalesOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface SalesOrderRepository extends JpaRepository<SalesOrder,Long> { List<SalesOrder> findAllByOrderByIdDesc(); }
