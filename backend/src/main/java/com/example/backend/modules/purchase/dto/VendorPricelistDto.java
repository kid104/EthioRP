package com.example.backend.modules.purchase.dto;

import java.math.BigDecimal;

public record VendorPricelistDto(
    Long id,
    Long vendorId,
    String vendorName,
    Long productId,
    String productName,
    BigDecimal price,
    BigDecimal minQuantity,
    int deliveryLeadTimeDays,
    String currency
) {}
