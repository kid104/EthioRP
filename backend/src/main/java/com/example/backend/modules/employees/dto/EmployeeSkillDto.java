package com.example.backend.modules.employees.dto;

public record EmployeeSkillDto(
        Long id,
        Long employeeId,
        String employeeName,
        String departmentName,
        String skillType,
        String skillName,
        String levelName,
        int levelProgress) {
}
