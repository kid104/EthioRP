package com.example.backend.modules.employees.repository;

import com.example.backend.modules.employees.entity.EmployeeSkill;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EmployeeSkillRepository extends JpaRepository<EmployeeSkill, Long> {
    List<EmployeeSkill> findByEmployeeIdOrderBySkillTypeAscSkillNameAsc(Long employeeId);

    List<EmployeeSkill> findAllByOrderByEmployeeNameAscSkillTypeAscSkillNameAsc();
}
