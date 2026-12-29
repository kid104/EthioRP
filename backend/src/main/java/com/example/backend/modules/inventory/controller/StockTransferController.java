package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.*;
import com.example.backend.modules.inventory.service.StockTransferService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/transfers")
public class StockTransferController {

    private final StockTransferService transferService;

    public StockTransferController(StockTransferService transferService) {
        this.transferService = transferService;
    }

    @GetMapping("/overview")
    public List<OperationOverviewCardDto> overview() {
        return transferService.getOverview();
    }

    @GetMapping
    public List<StockTransferDto> list(
        @RequestParam(required = false) Long operationTypeId,
        @RequestParam(required = false) String state
    ) {
        return transferService.listTransfers(operationTypeId, state);
    }

    @GetMapping("/history")
    public List<StockMoveLineDto> history(@RequestParam(required = false) Long productId) {
        return transferService.listMoveHistory(productId);
    }

    @PostMapping
    public ResponseEntity<StockTransferDto> create(@RequestBody StockTransferDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(transferService.create(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<StockTransferDto> update(@PathVariable Long id, @RequestBody StockTransferDto dto) {
        return transferService.update(id, dto)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/{id}/validate")
    public ResponseEntity<ValidateTransferResponse> validate(
        @PathVariable Long id,
        @RequestParam(required = false) Boolean createBackorder
    ) {
        return ResponseEntity.ok(transferService.validate(id, createBackorder));
    }
}
