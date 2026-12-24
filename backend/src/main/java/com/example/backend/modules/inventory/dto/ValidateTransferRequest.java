package com.example.backend.modules.inventory.dto;

public record ValidateTransferRequest(
    boolean createBackorder
) {}
