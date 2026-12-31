package com.example.backend.modules.expenses.repository;
import com.example.backend.modules.expenses.entity.EmployeeExpense; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface EmployeeExpenseRepository extends JpaRepository<EmployeeExpense,Long>{List<EmployeeExpense> findAllByOrderByExpenseDateDescIdDesc(); List<EmployeeExpense> findByEmployeeIdOrderByExpenseDateDesc(Long employeeId);}
