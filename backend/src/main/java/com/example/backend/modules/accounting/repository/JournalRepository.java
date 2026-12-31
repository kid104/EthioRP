package com.example.backend.modules.accounting.repository;
import com.example.backend.modules.accounting.entity.Journal; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface JournalRepository extends JpaRepository<Journal,Long> { List<Journal> findByActiveTrueOrderByNameAsc(); Optional<Journal> findByCode(String code); }
