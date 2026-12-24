package com.example.backend.modules.employees.model;

import jakarta.persistence.*;

@Entity
@Table(name = "hr_employee_skills")
public class EmployeeSkill {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "employee_id", nullable = false)
    private Employee employee;

    @Column(nullable = false, length = 80)
    private String skillType; // e.g., Technical, Language, Management

    @Column(nullable = false, length = 100)
    private String skillName; // e.g., Flutter, Spring Boot, Amharic

    @Column(nullable = false, length = 60)
    private String levelName; // e.g., Beginner, Intermediate, Advanced, Expert

    @Column(nullable = false)
    private int levelProgress = 50; // 0..100

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Employee getEmployee() {
        return employee;
    }

    public void setEmployee(Employee employee) {
        this.employee = employee;
    }

    public String getSkillType() {
        return skillType;
    }

    public void setSkillType(String skillType) {
        this.skillType = skillType;
    }

    public String getSkillName() {
        return skillName;
    }

    public void setSkillName(String skillName) {
        this.skillName = skillName;
    }

    public String getLevelName() {
        return levelName;
    }

    public void setLevelName(String levelName) {
        this.levelName = levelName;
    }

    public int getLevelProgress() {
        return levelProgress;
    }

    public void setLevelProgress(int levelProgress) {
        this.levelProgress = levelProgress;
    }
}
