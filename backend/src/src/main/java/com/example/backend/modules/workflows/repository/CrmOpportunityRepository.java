package com.example.backend.modules.workflows.repository;
import com.example.backend.modules.workflows.entity.CrmOpportunity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface CrmOpportunityRepository extends JpaRepository<CrmOpportunity,Long> { List<CrmOpportunity> findAllByOrderByIdDesc(); }
