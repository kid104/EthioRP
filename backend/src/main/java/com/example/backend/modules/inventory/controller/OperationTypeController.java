package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.OperationTypeDto;
import com.example.backend.modules.inventory.service.OperationTypeService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/operation-types")
public class OperationTypeController {

    private final OperationTypeService opTypeService;

    public OperationTypeController(OperationTypeService opTypeService) {
        this.opTypeService = opTypeService;
    }

    @GetMapping
    public List<OperationTypeDto> list(@RequestParam(defaultValue = "false") boolean archived) {
        return opTypeService.list(archived);
    }

    @PostMapping
    public ResponseEntity<OperationTypeDto> create(@RequestBody OperationTypeDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(opTypeService.create(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<OperationTypeDto> update(@PathVariable Long id, @RequestBody OperationTypeDto dto) {
        return opTypeService.update(id, dto)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/archive")
    public ResponseEntity<OperationTypeDto> archive(@PathVariable Long id) {
        return opTypeService.setActive(id, false)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/restore")
    public ResponseEntity<OperationTypeDto> restore(@PathVariable Long id) {
        return opTypeService.setActive(id, true)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
}
