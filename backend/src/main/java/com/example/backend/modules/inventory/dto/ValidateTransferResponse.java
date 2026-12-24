package com.example.backend.modules.inventory.dto;

public record ValidateTransferResponse(
    StockTransferDto validated,
    StockTransferDto backorder,
    boolean needsBackorderConfirmation
) {}
