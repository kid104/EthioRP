package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.BillOfMaterials;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface BillOfMaterialsRepository extends JpaRepository<BillOfMaterials,Long> { List<BillOfMaterials> findAllByOrderByIdDesc(); }
