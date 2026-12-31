package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.PosOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface PosOrderRepository extends JpaRepository<PosOrder,Long> { List<PosOrder> findAllByOrderByIdDesc(); }
