package com.example.backend.modules.purchase.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

public record PurchaseOrderDto(
    Long id,
    String reference,
    Long vendorId,
    String vendorName,
    String vendorRef,
    String companyName,
    String buyerName,
    String state,
    String billingStatus,
    Instant orderDeadline,
    Instant expectedArrival,
    Instant confirmationDate,
    boolean askConfirmation,
    boolean favorite,
    String sourceDocument,
    Long deliverToOperationTypeId,
    String deliverToOperationTypeName,
    Long deliverToLocationId,
    String deliverToLocationName,
    Long receiptTransferId,
    String receiptTransferRef,
    String termsAndConditions,
    BigDecimal untaxedTotal,
    BigDecimal taxTotal,
    BigDecimal total,
    List<PurchaseOrderLineDto> lines
) {}
