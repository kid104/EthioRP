package com.example.backend.modules.expenses.repository;
import com.example.backend.modules.expenses.entity.ExpenseCategory; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface ExpenseCategoryRepository extends JpaRepository<ExpenseCategory,Long>{List<ExpenseCategory> findAllByOrderByNameAsc(); Optional<ExpenseCategory> findByNameIgnoreCase(String name);}
