package com.example.backend.modules.inventory.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

public record StockTransferDto(
    Long id,
    String reference,
    Long operationTypeId,
    String operationTypeName,
    String operationCode,
    String backorderPolicy,
    Long sourceLocationId,
    String sourceLocationName,
    Long destinationLocationId,
    String destinationLocationName,
    String partnerName,
    String sourceDocument,
    String state,
    LocalDate scheduledDate,
    Instant doneAt,
    Long backorderOfId,
    String backorderOfReference,
    List<StockMoveDto> moves
) {}
