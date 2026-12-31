package com.example.backend.modules.accounting.repository;
import com.example.backend.modules.accounting.entity.JournalEntry; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface JournalEntryRepository extends JpaRepository<JournalEntry,Long> { List<JournalEntry> findAllByOrderByEntryDateDescIdDesc(); Optional<JournalEntry> findByIdempotencyKey(String key); List<JournalEntry> findByStatusOrderByEntryDateDesc(String status); }
