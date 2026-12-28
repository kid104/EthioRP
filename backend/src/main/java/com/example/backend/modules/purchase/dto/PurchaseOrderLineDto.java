package com.example.backend.modules.purchase.dto;

import java.math.BigDecimal;

public record PurchaseOrderLineDto(
    Long id,
    Long productId,
    String productName,
    String lineType,
    String description,
    BigDecimal quantity,
    BigDecimal receivedQty,
    BigDecimal billedQty,
    BigDecimal unitPrice,
    BigDecimal taxPercent,
    BigDecimal subtotal,
    int sequence
) {}
