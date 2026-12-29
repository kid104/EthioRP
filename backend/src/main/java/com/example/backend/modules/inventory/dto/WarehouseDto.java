package com.example.backend.modules.inventory.dto;

public record WarehouseDto(
    Long id,
    String name,
    String shortName,
    String companyName,
    String address,
    boolean active
) {}
