package com.example.backend.modules.inventory.dto;

import java.math.BigDecimal;

public record ProductDto(
        Long id,
        String name,
        String internalRef,
        String productType,
        boolean canSell,
        boolean canPurchase,
        String invoicingPolicy,
        boolean trackInventory,
        String trackingMethod,
        BigDecimal salesPrice,
        BigDecimal costPrice,
        BigDecimal quantityOnHand,
        String salesTaxes,
        String purchaseTaxes,
        String category,
        String companyName,
        String imageUrl,
        String internalNotes,
        boolean favorite,
        int variantCount,
        boolean active
) {}
