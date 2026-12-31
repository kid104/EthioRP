package com.example.backend.modules.invoicing.repository;
import com.example.backend.modules.invoicing.entity.Invoice; import org.springframework.data.jpa.repository.JpaRepository; import java.util.*;
public interface InvoiceRepository extends JpaRepository<Invoice,Long>{ List<Invoice> findAllByOrderByInvoiceDateDescIdDesc(); Optional<Invoice> findByNumber(String number); }
