package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;
import java.time.Instant;

public record StockMoveLineDto(
    Long id,
    String reference,
    Long productId,
    String productName,
    String sourceLocationName,
    String destinationLocationName,
    String lotNumber,
    BigDecimal quantity,
    String state,
    Instant recordedAt
) {}
