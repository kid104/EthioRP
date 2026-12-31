package com.example.backend.modules.expenses.dto;
import java.math.BigDecimal; import java.time.LocalDate;
public record ExpenseRequest(Long employeeId,Long categoryId,String description,LocalDate expenseDate,BigDecimal quantity,BigDecimal unitPrice,BigDecimal taxAmount,String paymentMethod,String vendorName,String receiptUrl,String notes,Long journalId,Long expenseAccountId,Long payableAccountId,Long paymentAccountId){}
