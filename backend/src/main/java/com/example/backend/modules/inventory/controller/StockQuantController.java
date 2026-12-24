package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.StockAdjustRequest;
import com.example.backend.modules.inventory.dto.StockQuantDto;
import com.example.backend.modules.inventory.dto.StockRelocateRequest;
import com.example.backend.modules.inventory.service.StockQuantService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/physical-inventory")
public class StockQuantController {

    private final StockQuantService quantService;

    public StockQuantController(StockQuantService quantService) {
        this.quantService = quantService;
    }

    @GetMapping
    public List<StockQuantDto> list(
        @RequestParam(required = false) Long locationId,
        @RequestParam(required = false) Long productId
    ) {
        return quantService.listPhysicalInventory(locationId, productId);
    }

    @PostMapping("/adjust")
    public ResponseEntity<StockQuantDto> adjust(@RequestBody StockAdjustRequest req) {
        return ResponseEntity.ok(quantService.adjustStock(req));
    }

    @PostMapping("/relocate")
    public ResponseEntity<StockQuantDto> relocate(@RequestBody StockRelocateRequest req) {
        return ResponseEntity.ok(quantService.relocateStock(req));
    }
}
