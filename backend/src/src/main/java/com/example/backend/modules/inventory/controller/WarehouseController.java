package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.WarehouseDto;
import com.example.backend.modules.inventory.service.WarehouseService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/warehouses")
public class WarehouseController {

    private final WarehouseService warehouseService;

    public WarehouseController(WarehouseService warehouseService) {
        this.warehouseService = warehouseService;
    }

    @GetMapping
    public List<WarehouseDto> list(@RequestParam(defaultValue = "false") boolean archived) {
        return warehouseService.list(archived);
    }

    @PostMapping
    public ResponseEntity<WarehouseDto> create(@RequestBody WarehouseDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(warehouseService.create(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<WarehouseDto> update(@PathVariable Long id, @RequestBody WarehouseDto dto) {
        return warehouseService.update(id, dto)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/archive")
    public ResponseEntity<WarehouseDto> archive(@PathVariable Long id) {
        return warehouseService.setActive(id, false)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/restore")
    public ResponseEntity<WarehouseDto> restore(@PathVariable Long id) {
        return warehouseService.setActive(id, true)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
}
