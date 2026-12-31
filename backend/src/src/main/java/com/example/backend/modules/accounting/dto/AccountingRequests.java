package com.example.backend.modules.accounting.dto;
import java.math.BigDecimal; import java.time.LocalDate; import java.util.List;
public final class AccountingRequests {
 private AccountingRequests(){}
 public record AccountRequest(String code,String name,String type,String category,String currency,Boolean reconcile,Boolean active){}
 public record JournalRequest(String name,String code,String type,Long defaultAccountId,Boolean active){}
 public record LineRequest(Long accountId,BigDecimal debit,BigDecimal credit,String label){}
 public record EntryRequest(Long journalId,LocalDate entryDate,String reference,String description,Long partnerContactId,String sourceType,Long sourceId,String idempotencyKey,List<LineRequest> lines){}
}
