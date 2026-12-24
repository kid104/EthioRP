package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.StockAdjustRequest;
import com.example.backend.modules.inventory.dto.StockQuantDto;
import com.example.backend.modules.inventory.dto.StockRelocateRequest;
import com.example.backend.modules.inventory.entity.LocationType;
import com.example.backend.modules.inventory.entity.Product;
import com.example.backend.modules.inventory.entity.StockLocation;
import com.example.backend.modules.inventory.entity.StockQuant;
import com.example.backend.modules.inventory.repository.ProductRepository;
import com.example.backend.modules.inventory.repository.StockLocationRepository;
import com.example.backend.modules.inventory.repository.StockQuantRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

@Service
public class StockQuantService {

    private final StockQuantRepository quantRepository;
    private final ProductRepository productRepository;
    private final StockLocationRepository locationRepository;

    public StockQuantService(
        StockQuantRepository quantRepository,
        ProductRepository productRepository,
        StockLocationRepository locationRepository
    ) {
        this.quantRepository = quantRepository;
        this.productRepository = productRepository;
        this.locationRepository = locationRepository;
    }

    @Transactional(readOnly = true)
    public List<StockQuantDto> listPhysicalInventory(Long locationId, Long productId) {
        return quantRepository
            .findPhysicalInventory(LocationType.INTERNAL, locationId, productId)
            .stream()
            .map(this::toDto)
            .toList();
    }

    @Transactional
    public StockQuantDto adjustStock(StockAdjustRequest req) {
        Product product = productRepository.findById(req.productId())
            .orElseThrow(() -> new IllegalArgumentException("Product not found: " + req.productId()));
        if (!product.isTrackInventory() || !"GOODS".equalsIgnoreCase(product.getProductType())) {
            throw new IllegalStateException("Only tracked GOODS can appear in Physical Inventory.");
        }
        StockLocation location = locationRepository.findById(req.locationId())
            .orElseThrow(() -> new IllegalArgumentException("Location not found: " + req.locationId()));

        String lot = (req.lotNumber() == null || req.lotNumber().isBlank()) ? "" : req.lotNumber().trim();
        StockQuant quant = quantRepository
            .findByProductIdAndLocationIdAndLotNumber(product.getId(), location.getId(), lot)
            .orElseGet(() -> {
                StockQuant q = new StockQuant();
                q.setProduct(product);
                q.setLocation(location);
                q.setLotNumber(lot);
                q.setReservedQuantity(BigDecimal.ZERO);
                return q;
            });

        quant.setQuantity(req.countedQuantity() != null ? req.countedQuantity() : BigDecimal.ZERO);
        quant.setUpdatedAt(Instant.now());
        StockQuant saved = quantRepository.save(quant);
        syncProductOnHand(product);
        return toDto(saved);
    }

    @Transactional
    public StockQuantDto relocateStock(StockRelocateRequest req) {
        StockQuant source = quantRepository.findById(req.quantId())
            .orElseThrow(() -> new IllegalArgumentException("Stock quant not found: " + req.quantId()));
        StockLocation dest = locationRepository.findById(req.destinationLocationId())
            .orElseThrow(() -> new IllegalArgumentException("Destination location not found: " + req.destinationLocationId()));

        BigDecimal moveQty = req.quantity() != null ? req.quantity() : source.getQuantity();
        if (moveQty.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Quantity to relocate must be greater than zero.");
        }
        if (moveQty.compareTo(source.getQuantity()) > 0) {
            throw new IllegalArgumentException("Cannot relocate more than available on hand.");
        }

        // Decrease source
        source.setQuantity(source.getQuantity().subtract(moveQty));
        source.setUpdatedAt(Instant.now());
        quantRepository.save(source);

        // Increase destination
        String lot = source.getLotNumber() != null ? source.getLotNumber() : "";
        StockQuant target = quantRepository
            .findByProductIdAndLocationIdAndLotNumber(source.getProduct().getId(), dest.getId(), lot)
            .orElseGet(() -> {
                StockQuant q = new StockQuant();
                q.setProduct(source.getProduct());
                q.setLocation(dest);
                q.setLotNumber(lot);
                q.setQuantity(BigDecimal.ZERO);
                q.setReservedQuantity(BigDecimal.ZERO);
                return q;
            });

        target.setQuantity(target.getQuantity().add(moveQty));
        target.setUpdatedAt(Instant.now());
        StockQuant savedTarget = quantRepository.save(target);
        syncProductOnHand(source.getProduct());
        return toDto(savedTarget);
    }

    private void syncProductOnHand(Product product) {
        BigDecimal total = quantRepository.sumInternalQuantityByProductId(product.getId());
        product.setQuantityOnHand(total != null ? total.doubleValue() : 0.0);
        productRepository.save(product);
    }

    private StockQuantDto toDto(StockQuant q) {
        BigDecimal available = q.getQuantity().subtract(q.getReservedQuantity());
        return new StockQuantDto(
            q.getId(),
            q.getProduct().getId(),
            q.getProduct().getName(),
            q.getProduct().getInternalRef(),
            q.getProduct().getTrackingMethod(),
            q.getLocation().getId(),
            q.getLocation().getFullName(),
            (q.getLotNumber() == null || q.getLotNumber().isBlank()) ? null : q.getLotNumber(),
            q.getQuantity(),
            q.getReservedQuantity(),
            available,
            q.getUpdatedAt()
        );
    }
}
