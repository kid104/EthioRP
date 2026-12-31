package com.example.backend.modules.employees.repository;

import com.example.backend.modules.employees.entity.EmployeeTag;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface EmployeeTagRepository extends JpaRepository<EmployeeTag, Long> {
    Optional<EmployeeTag> findByNameIgnoreCase(String name);
}
