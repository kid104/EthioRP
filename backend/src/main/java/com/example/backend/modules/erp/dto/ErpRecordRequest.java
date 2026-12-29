package com.example.backend.modules.erp.dto;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
public record ErpRecordRequest(@NotBlank @Size(max=180) String name, @Size(max=80) String reference,
 @Size(max=180) String partnerName, @Size(max=40) String status, @DecimalMin("0.0") BigDecimal amount,
 @Size(max=10) String currency, String description, String metadataJson, String dueDate) {}
