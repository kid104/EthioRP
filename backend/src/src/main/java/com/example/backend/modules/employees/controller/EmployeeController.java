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
            @RequestParam(required = false) String q,
            @RequestParam(required = false, defaultValue = "false") boolean archived) {
        return service.listEmployees(departmentId, company, q, archived);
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

    @PutMapping("/{id}/archive")
    public EmployeeDto archiveEmployee(@PathVariable Long id) {
        return service.setEmployeeActive(id, false);
    }

    @PutMapping("/{id}/restore")
    public EmployeeDto restoreEmployee(@PathVariable Long id) {
        return service.setEmployeeActive(id, true);
    }

    @DeleteMapping("/{id}")
    public void deleteEmployeePermanently(@PathVariable Long id) {
        service.deleteEmployeePermanently(id);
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
