package com.example.backend.modules.purchase.dto;

public record PurchaseKpiDto(
    long newRfqCount,
    long rfqSentCount,
    long lateRfqCount,
    long notAcknowledgedCount,
    long lateReceiptCount,
    double otdPercent,
    double avgDaysToOrder
) {}
