package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;

public record StockAdjustRequest(
    Long productId,
    Long locationId,
    String lotNumber,
    BigDecimal countedQuantity,
    String reason
) {}
