package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;

public record ReplenishmentOrderRequest(
    BigDecimal quantity
) {}
