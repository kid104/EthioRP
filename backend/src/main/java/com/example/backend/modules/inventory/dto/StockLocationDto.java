package com.example.backend.modules.inventory.dto;

public record StockLocationDto(
    Long id,
    String name,
    String fullName,
    Long warehouseId,
    String warehouseName,
    Long parentId,
    String parentFullName,
    String locationType,
    boolean scrapLocation,
    boolean returnLocation,
    String barcode,
    boolean active
) {}
