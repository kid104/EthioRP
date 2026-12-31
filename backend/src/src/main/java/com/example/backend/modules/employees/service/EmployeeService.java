package com.example.backend.modules.employees.service;

import com.example.backend.modules.employees.dto.DepartmentDto;
import com.example.backend.modules.employees.dto.EmployeeDto;
import com.example.backend.modules.employees.dto.EmployeeSkillDto;
import com.example.backend.modules.employees.entity.Employee;
import com.example.backend.modules.employees.repository.EmployeeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Service
public class EmployeeService {

    private static final Pattern SKILL_PATTERN = Pattern.compile("^(.+?)\\s*\\(([^\\d]+?)\\s*(\\d+)%\\)$");

    private final EmployeeRepository employeeRepo;

    public EmployeeService(EmployeeRepository employeeRepo) {
        this.employeeRepo = employeeRepo;
    }

    @Transactional(readOnly = true)
    public List<EmployeeDto> listEmployees(Long departmentId, String company, String query, boolean archived) {
        List<Employee> rows = archived
                ? employeeRepo.findByActiveFalseOrderByNameAsc()
                : employeeRepo.findByActiveTrueOrderByNameAsc();

        String q = query == null ? "" : query.trim().toLowerCase();
        String c = company == null ? "" : company.trim().toLowerCase();

        // Map synthetic departmentId back to departmentName if the frontend filters by
        // departmentId
        String filterDeptName = null;
        if (departmentId != null) {
            filterDeptName = listDepartments().stream()
                    .filter(d -> Objects.equals(d.id(), departmentId))
                    .map(DepartmentDto::name)
                    .findFirst()
                    .orElse(null);
        }
        final String targetDept = filterDeptName;

        return rows.stream()
                .filter(e -> targetDept == null
                        || (e.getDepartmentName() != null && e.getDepartmentName().equalsIgnoreCase(targetDept)))
                .filter(e -> c.isEmpty() || "all".equals(c)
                        || (e.getCompanyName() != null && e.getCompanyName().toLowerCase().equals(c)))
                .filter(e -> q.isEmpty()
                        || contains(e.getName(), q)
                        || contains(e.getJobTitle(), q)
                        || contains(e.getWorkEmail(), q)
                        || contains(e.getWorkPhone(), q)
                        || contains(e.getDepartmentName(), q))
                .map(this::toDto)
                .toList();
    }

    @Transactional(readOnly = true)
    public EmployeeDto getEmployee(Long id) {
        return toDto(employeeRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Employee not found: " + id)));
    }

    @Transactional
    public EmployeeDto saveEmployee(Long id, EmployeeDto dto) {
        Employee e = (id == null) ? new Employee()
                : employeeRepo.findById(id)
                        .orElseThrow(() -> new IllegalArgumentException("Employee not found: " + id));

        e.setName(dto.name());
        e.setJobTitle(dto.jobTitle());
        e.setWorkEmail(dto.workEmail());
        e.setWorkPhone(dto.workPhone());
        e.setCompanyName(dto.companyName() == null || dto.companyName().isBlank() ? "EthioRP" : dto.companyName());
        e.setWorkLocation(dto.workLocation());
        if (dto.avatarColor() != null && !dto.avatarColor().isBlank()) {
            e.setAvatarColor(dto.avatarColor());
        }
        e.setAvatarUrl(dto.avatarUrl());
        e.setContractStartDate(dto.contractStartDate());
        e.setContractEndDate(dto.contractEndDate());
        e.setPrivateEmail(dto.privateEmail());
        e.setPrivatePhone(dto.privatePhone());
        e.setHomeAddress(dto.homeAddress());
        e.setGender(dto.gender());
        e.setEmergencyContact(dto.emergencyContact());
        e.setEmergencyPhone(dto.emergencyPhone());
        e.setActive(dto.active());

        // Resolve department name either directly or from synthetic departmentId
        if (dto.departmentName() != null && !dto.departmentName().isBlank()) {
            e.setDepartmentName(dto.departmentName().trim());
        } else if (dto.departmentId() != null) {
            listDepartments().stream()
                    .filter(d -> Objects.equals(d.id(), dto.departmentId()))
                    .map(DepartmentDto::name)
                    .findFirst()
                    .ifPresent(e::setDepartmentName);
        }

        if (dto.tags() != null) {
            String joinedTags = dto.tags().stream()
                    .filter(Objects::nonNull)
                    .map(String::trim)
                    .filter(t -> !t.isEmpty())
                    .distinct()
                    .collect(Collectors.joining(", "));
            e.setTags(joinedTags.isEmpty() ? null : joinedTags);
        }

        return toDto(employeeRepo.save(e));
    }

    @Transactional
    public EmployeeDto setEmployeeActive(Long id, boolean active) {
        Employee e = employeeRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Employee not found: " + id));
        e.setActive(active);
        return toDto(employeeRepo.save(e));
    }

    @Transactional
    public void deleteEmployeePermanently(Long id) {
        if (!employeeRepo.existsById(id)) {
            throw new IllegalArgumentException("Employee not found: " + id);
        }
        employeeRepo.deleteById(id);
    }

    @Transactional
    public void deleteEmployee(Long id) {
        setEmployeeActive(id, false);
    }

    // Departments derived dynamically from the single employees table
    @Transactional(readOnly = true)
    public List<DepartmentDto> listDepartments() {
        List<Employee> active = employeeRepo.findByActiveTrueOrderByNameAsc();
        Map<String, Long> counts = active.stream()
                .map(Employee::getDepartmentName)
                .filter(name -> name != null && !name.isBlank())
                .collect(Collectors.groupingBy(String::trim, TreeMap::new, Collectors.counting()));

        List<DepartmentDto> result = new ArrayList<>();
        long syntheticId = 1L;
        for (Map.Entry<String, Long> entry : counts.entrySet()) {
            result.add(new DepartmentDto(
                    syntheticId++,
                    entry.getKey(),
                    "EthioRP",
                    null,
                    null,
                    null,
                    null,
                    "#1D4ED8",
                    entry.getValue(),
                    true));
        }
        return result;
    }

    @Transactional
    public DepartmentDto saveDepartment(Long id, DepartmentDto dto) {
        // Single-table mode: departments exist as values on employees.department_name
        return new DepartmentDto(
                id != null ? id : 0L,
                dto.name(),
                dto.companyName() == null || dto.companyName().isBlank() ? "EthioRP" : dto.companyName(),
                null,
                null,
                null,
                null,
                dto.color() == null || dto.color().isBlank() ? "#1D4ED8" : dto.color(),
                employeeRepo.countByDepartmentNameAndActiveTrue(dto.name()),
                true);
    }

    // Skills Inventory (Reporting) parsed from employees.skills
    @Transactional(readOnly = true)
    public List<EmployeeSkillDto> listSkillsInventory() {
        List<EmployeeSkillDto> all = new ArrayList<>();
        for (Employee e : employeeRepo.findByActiveTrueOrderByNameAsc()) {
            all.addAll(parseSkills(e));
        }
        return all;
    }

    @Transactional
    public EmployeeSkillDto addSkill(Long employeeId, EmployeeSkillDto dto) {
        Employee e = employeeRepo.findById(employeeId)
                .orElseThrow(() -> new IllegalArgumentException("Employee not found: " + employeeId));

        int progress = Math.max(0, Math.min(100, dto.levelProgress()));
        String entry = String.format("%s (%s %d%%)", dto.skillName().trim(), dto.levelName().trim(), progress);

        String existing = e.getSkills();
        e.setSkills((existing == null || existing.isBlank()) ? entry : existing + ", " + entry);
        employeeRepo.save(e);

        List<EmployeeSkillDto> parsed = parseSkills(e);
        return parsed.get(parsed.size() - 1);
    }

    @Transactional
    public void deleteSkill(Long skillId) {
        // Single-table mode: no separate skill row ID
    }

    private boolean contains(String value, String q) {
        return value != null && value.toLowerCase().contains(q);
    }

    private List<String> parseTags(String raw) {
        if (raw == null || raw.isBlank())
            return List.of();
        return Arrays.stream(raw.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .sorted()
                .toList();
    }

    private List<EmployeeSkillDto> parseSkills(Employee e) {
        if (e.getSkills() == null || e.getSkills().isBlank())
            return List.of();
        List<EmployeeSkillDto> list = new ArrayList<>();
        long syntheticSkillId = e.getId() * 100L;
        for (String part : e.getSkills().split(",")) {
            String trimmed = part.trim();
            if (trimmed.isEmpty())
                continue;
            Matcher m = SKILL_PATTERN.matcher(trimmed);
            if (m.matches()) {
                list.add(new EmployeeSkillDto(
                        syntheticSkillId++,
                        e.getId(),
                        e.getName(),
                        e.getDepartmentName(),
                        "Skill",
                        m.group(1).trim(),
                        m.group(2).trim(),
                        Integer.parseInt(m.group(3))));
            } else {
                list.add(new EmployeeSkillDto(
                        syntheticSkillId++,
                        e.getId(),
                        e.getName(),
                        e.getDepartmentName(),
                        "Skill",
                        trimmed,
                        "Intermediate",
                        50));
            }
        }
        return list;
    }

    private EmployeeDto toDto(Employee e) {
        return new EmployeeDto(
                e.getId(),
                e.getName(),
                e.getJobTitle(),
                e.getWorkEmail(),
                e.getWorkPhone(),
                null,
                e.getCompanyName(),
                e.getWorkLocation(),
                e.getAvatarUrl(),
                e.getAvatarColor(),
                null,
                e.getDepartmentName(),
                null,
                null,
                e.getContractStartDate(),
                e.getContractEndDate(),
                e.getPrivateEmail(),
                e.getPrivatePhone(),
                e.getHomeAddress(),
                null,
                e.getGender(),
                null,
                e.getEmergencyContact(),
                e.getEmergencyPhone(),
                e.isActive(),
                parseTags(e.getTags()),
                parseSkills(e));
    }
}