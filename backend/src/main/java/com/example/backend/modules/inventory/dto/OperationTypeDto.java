package com.example.backend.modules.inventory.dto;

public record OperationTypeDto(
    Long id,
    String name,
    String code,
    String sequencePrefix,
    Long warehouseId,
    String warehouseName,
    Long defaultSourceLocationId,
    String defaultSourceLocationName,
    Long defaultDestinationLocationId,
    String defaultDestinationLocationName,
    String backorderPolicy,
    String reservationMethod,
    boolean active
) {}
