package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;

public record StockRelocateRequest(
    Long quantId,
    Long destinationLocationId,
    BigDecimal quantity,
    String reason
) {}
