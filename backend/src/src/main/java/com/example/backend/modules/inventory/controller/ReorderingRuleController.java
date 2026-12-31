package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.ReorderingRuleDto;
import com.example.backend.modules.inventory.dto.ReplenishmentOrderRequest;
import com.example.backend.modules.inventory.dto.StockTransferDto;
import com.example.backend.modules.inventory.service.ReorderingRuleService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/replenishment")
public class ReorderingRuleController {

    private final ReorderingRuleService ruleService;

    public ReorderingRuleController(ReorderingRuleService ruleService) {
        this.ruleService = ruleService;
    }

    @GetMapping
    public List<ReorderingRuleDto> list(@RequestParam(defaultValue = "false") boolean archived) {
        return ruleService.list(archived);
    }

    @PostMapping
    public ResponseEntity<ReorderingRuleDto> create(@RequestBody ReorderingRuleDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ruleService.create(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ReorderingRuleDto> update(@PathVariable Long id, @RequestBody ReorderingRuleDto dto) {
        return ruleService.update(id, dto)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/archive")
    public ResponseEntity<ReorderingRuleDto> archive(@PathVariable Long id) {
        return ruleService.setActive(id, false)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/restore")
    public ResponseEntity<ReorderingRuleDto> restore(@PathVariable Long id) {
        return ruleService.setActive(id, true)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/{id}/order")
    public ResponseEntity<StockTransferDto> order(
        @PathVariable Long id,
        @RequestBody(required = false) ReplenishmentOrderRequest req
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(
            ruleService.orderReplenishment(id, req != null ? req.quantity() : null)
        );
    }
}
