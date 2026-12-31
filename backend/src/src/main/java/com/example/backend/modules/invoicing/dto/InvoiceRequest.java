package com.example.backend.modules.invoicing.dto;
import java.math.BigDecimal; import java.time.LocalDate; import java.util.List;
public record InvoiceRequest(String type,Long partnerId,LocalDate invoiceDate,LocalDate dueDate,String partnerReference,String currency,String notes,Long journalId,Long controlAccountId,Long counterpartAccountId,Long taxAccountId,List<Line> lines){
 public record Line(Long productId,String description,BigDecimal quantity,BigDecimal unitPrice,BigDecimal discount,BigDecimal taxRate){}
}
