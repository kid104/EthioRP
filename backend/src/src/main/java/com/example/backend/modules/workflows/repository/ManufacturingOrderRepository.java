package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.ManufacturingOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface ManufacturingOrderRepository extends JpaRepository<ManufacturingOrder,Long> { List<ManufacturingOrder> findAllByOrderByIdDesc(); }
