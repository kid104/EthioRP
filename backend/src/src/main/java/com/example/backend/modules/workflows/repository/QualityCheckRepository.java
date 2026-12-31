package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.QualityCheck;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface QualityCheckRepository extends JpaRepository<QualityCheck,Long> { List<QualityCheck> findAllByOrderByIdDesc(); }
