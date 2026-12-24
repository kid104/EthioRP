package com.example.backend.modules.employees.controller;

import com.example.backend.modules.employees.dto.DepartmentDto;
import com.example.backend.modules.employees.dto.EmployeeDto;
import com.example.backend.modules.employees.dto.EmployeeSkillDto;
import com.example.backend.modules.employees.service.EmployeeService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/employees")
@CrossOrigin(origins = "*")
public class EmployeeController {

    private final EmployeeService service;

    public EmployeeController(EmployeeService service) {
        this.service = service;
    }

    @GetMapping
    public List<EmployeeDto> listEmployees(
            @RequestParam(required = false) Long departmentId,
            @RequestParam(required = false) String company,
            @RequestParam(required = false) String q) {
        return service.listEmployees(departmentId, company, q);
    }

    @GetMapping("/{id}")
    public EmployeeDto getEmployee(@PathVariable Long id) {
        return service.getEmployee(id);
    }

    @PostMapping
    public EmployeeDto createEmployee(@RequestBody EmployeeDto dto) {
        return service.saveEmployee(null, dto);
    }

    @PutMapping("/{id}")
    public EmployeeDto updateEmployee(@PathVariable Long id, @RequestBody EmployeeDto dto) {
        return service.saveEmployee(id, dto);
    }

    @DeleteMapping("/{id}")
    public void archiveEmployee(@PathVariable Long id) {
        service.deleteEmployee(id);
    }

    @GetMapping("/departments")
    public List<DepartmentDto> listDepartments() {
        return service.listDepartments();
    }

    @PostMapping("/departments")
    public DepartmentDto createDepartment(@RequestBody DepartmentDto dto) {
        return service.saveDepartment(null, dto);
    }

    @PutMapping("/departments/{id}")
    public DepartmentDto updateDepartment(@PathVariable Long id, @RequestBody DepartmentDto dto) {
        return service.saveDepartment(id, dto);
    }

    @GetMapping("/skills-inventory")
    public List<EmployeeSkillDto> skillsInventory() {
        return service.listSkillsInventory();
    }

    @PostMapping("/{employeeId}/skills")
    public EmployeeSkillDto addSkill(@PathVariable Long employeeId, @RequestBody EmployeeSkillDto dto) {
        return service.addSkill(employeeId, dto);
    }

    @DeleteMapping("/skills/{skillId}")
    public void deleteSkill(@PathVariable Long skillId) {
        service.deleteSkill(skillId);
    }
}
