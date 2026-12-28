package com.example.backend.modules.purchase.controller;

import com.example.backend.modules.purchase.dto.PurchaseKpiDto;
import com.example.backend.modules.purchase.dto.PurchaseOrderDto;
import com.example.backend.modules.purchase.dto.VendorPricelistDto;
import com.example.backend.modules.purchase.service.PurchaseService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/purchase")
public class PurchaseController {

    private final PurchaseService service;

    public PurchaseController(PurchaseService service) {
        this.service = service;
    }

    @GetMapping("/orders")
    public List<PurchaseOrderDto> listOrders(
        @RequestParam(defaultValue = "false") boolean ordersOnly,
        @RequestParam(required = false) String query
    ) {
        return service.listOrders(ordersOnly, query);
    }

    @GetMapping("/orders/{id}")
    public ResponseEntity<PurchaseOrderDto> getOrder(@PathVariable Long id) {
        return service.getOrder(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/kpis")
    public PurchaseKpiDto getKpis() {
        return service.getKpis();
    }

    @PostMapping("/orders")
    public ResponseEntity<PurchaseOrderDto> createOrder(@RequestBody PurchaseOrderDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.createOrder(dto));
    }

    @PutMapping("/orders/{id}")
    public ResponseEntity<PurchaseOrderDto> updateOrder(
        @PathVariable Long id,
        @RequestBody PurchaseOrderDto dto
    ) {
        return service.updateOrder(id, dto)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/orders/{id}/send-rfq")
    public ResponseEntity<PurchaseOrderDto> sendRfq(@PathVariable Long id) {
        return service.sendRfq(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/orders/{id}/confirm")
    public ResponseEntity<PurchaseOrderDto> confirmOrder(@PathVariable Long id) {
        return service.confirmOrder(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/orders/{id}/cancel")
    public ResponseEntity<PurchaseOrderDto> cancelOrder(@PathVariable Long id) {
        return service.cancelOrder(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/orders/{id}/reset-draft")
    public ResponseEntity<PurchaseOrderDto> resetToDraft(@PathVariable Long id) {
        return service.resetToDraft(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/orders/{id}/favorite")
    public ResponseEntity<PurchaseOrderDto> toggleFavorite(@PathVariable Long id) {
        return service.toggleFavorite(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/orders/{id}")
    public ResponseEntity<Void> deleteOrder(@PathVariable Long id) {
        return service.deleteOrder(id)
            ? ResponseEntity.noContent().build()
            : ResponseEntity.notFound().build();
    }

    // Vendor Pricelists
    @GetMapping("/pricelists")
    public List<VendorPricelistDto> listPricelists() {
        return service.listPricelists();
    }

    @PostMapping("/pricelists")
    public ResponseEntity<VendorPricelistDto> savePricelist(@RequestBody VendorPricelistDto dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.savePricelist(dto));
    }

    @DeleteMapping("/pricelists/{id}")
    public ResponseEntity<Void> deletePricelist(@PathVariable Long id) {
        service.deletePricelist(id);
        return ResponseEntity.noContent().build();
    }
}
