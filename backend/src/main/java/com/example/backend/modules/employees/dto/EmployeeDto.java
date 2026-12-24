package com.example.backend.modules.employees.dto;

import java.time.LocalDate;
import java.util.List;

public record EmployeeDto(
        Long id,
        String name,
        String jobTitle,
        String workEmail,
        String workPhone,
        String mobilePhone,
        String companyName,
        String workLocation,
        String avatarUrl,
        String avatarColor,
        Long departmentId,
        String departmentName,
        Long managerId,
        String managerName,
        LocalDate contractStartDate,
        LocalDate contractEndDate,
        String privateEmail,
        String privatePhone,
        String homeAddress,
        LocalDate birthday,
        String gender,
        String identificationNo,
        String emergencyContact,
        String emergencyPhone,
        boolean active,
        List<String> tags,
        List<EmployeeSkillDto> skills) {
}
