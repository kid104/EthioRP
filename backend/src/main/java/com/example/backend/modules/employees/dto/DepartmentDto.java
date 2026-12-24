package com.example.backend.modules.employees.dto;

public record DepartmentDto(
        Long id,
        String name,
        String companyName,
        Long parentId,
        String parentName,
        Long managerId,
        String managerName,
        String color,
        long employeeCount,
        boolean active) {
}
