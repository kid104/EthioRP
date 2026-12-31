package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;
import java.time.Instant;

public record StockQuantDto(
    Long id,
    Long productId,
    String productName,
    String productRef,
    String trackingMethod,
    Long locationId,
    String locationFullName,
    String lotNumber,
    BigDecimal quantity,
    BigDecimal reservedQuantity,
    BigDecimal availableQuantity,
    Instant updatedAt
) {}
