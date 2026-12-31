package com.example.backend.modules.accounting.repository;
import com.example.backend.modules.accounting.entity.Account; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface AccountRepository extends JpaRepository<Account,Long> { List<Account> findByActiveTrueOrderByCodeAsc(); Optional<Account> findByCode(String code); }
