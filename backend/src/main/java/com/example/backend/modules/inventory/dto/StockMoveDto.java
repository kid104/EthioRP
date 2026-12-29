package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;

public record StockMoveDto(
    Long id,
    Long productId,
    String productName,
    String productType,
    boolean trackInventory,
    String trackingMethod,
    BigDecimal demandQuantity,
    BigDecimal doneQuantity,
    String lotNumber,
    String state
) {}
