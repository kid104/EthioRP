package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;

public record ReorderingRuleDto(
    Long id,
    Long productId,
    String productName,
    String productRef,
    Long locationId,
    String locationFullName,
    BigDecimal onHandQty,
    BigDecimal forecastedQty,
    BigDecimal minQty,
    BigDecimal maxQty,
    BigDecimal multipleQty,
    BigDecimal toOrderQty,
    String route,
    String preferredVendor,
    BigDecimal vendorPrice,
    String triggerMode,
    boolean active
) {}
