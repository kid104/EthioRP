package com.example.backend.modules.inventory.dto;

public record OperationOverviewCardDto(
    Long operationTypeId,
    String name,
    String code,
    String warehouseName,
    long toProcessCount,
    long lateCount,
    long todayCount,
    long futureCount
) {}
