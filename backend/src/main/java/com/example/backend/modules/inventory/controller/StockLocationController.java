package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.StockLocationDto;
import com.example.backend.modules.inventory.service.StockLocationService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/locations")
public class StockLocationController {

    private final StockLocationService locationService;

    public StockLocationController(StockLocationService locationService) {
        this.locationService = locationService;
    }

    @GetMapping
    public List<StockLocationDto> list(
        @RequestParam(defaultValue = "false") boolean archived,
        @RequestParam(defaultValue = "false") boolean internalOnly
    ) {
        return locationService.list(archived, internalOnly);
    }

    @PostMapping
    public ResponseEntity<StockLocationDto> create(@RequestBody StockLocationDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(locationService.create(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<StockLocationDto> update(@PathVariable Long id, @RequestBody StockLocationDto dto) {
        return locationService.update(id, dto)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/archive")
    public ResponseEntity<StockLocationDto> archive(@PathVariable Long id) {
        return locationService.setActive(id, false)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/restore")
    public ResponseEntity<StockLocationDto> restore(@PathVariable Long id) {
        return locationService.setActive(id, true)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
}
