package com.example.backend.modules.employees.repository;

import com.example.backend.modules.employees.entity.Employee;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EmployeeRepository extends JpaRepository<Employee, Long> {
    List<Employee> findByActiveTrueOrderByNameAsc();

    List<Employee> findByActiveFalseOrderByNameAsc();

    List<Employee> findByDepartmentNameAndActiveTrueOrderByNameAsc(String departmentName);

    long countByDepartmentNameAndActiveTrue(String departmentName);
}