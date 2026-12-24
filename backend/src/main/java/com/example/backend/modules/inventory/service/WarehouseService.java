package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.WarehouseDto;
import com.example.backend.modules.inventory.entity.LocationType;
import com.example.backend.modules.inventory.entity.StockLocation;
import com.example.backend.modules.inventory.entity.Warehouse;
import com.example.backend.modules.inventory.repository.StockLocationRepository;
import com.example.backend.modules.inventory.repository.WarehouseRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class WarehouseService {

    private final WarehouseRepository warehouseRepository;
    private final StockLocationRepository locationRepository;

    public WarehouseService(
        WarehouseRepository warehouseRepository,
        StockLocationRepository locationRepository
    ) {
        this.warehouseRepository = warehouseRepository;
        this.locationRepository = locationRepository;
    }

    @Transactional(readOnly = true)
    public List<WarehouseDto> list(boolean archived) {
        List<Warehouse> rows = archived
            ? warehouseRepository.findByActiveFalseOrderByNameAsc()
            : warehouseRepository.findByActiveTrueOrderByNameAsc();
        return rows.stream().map(this::toDto).toList();
    }

    @Transactional
    public WarehouseDto create(WarehouseDto dto) {
        Warehouse w = new Warehouse();
        w.setName(dto.name().trim());
        w.setShortName(dto.shortName().trim().toUpperCase());
        w.setCompanyName((dto.companyName() == null || dto.companyName().isBlank()) ? "EthioRP" : dto.companyName().trim());
        w.setAddress(dto.address());
        w.setActive(true);
        Warehouse saved = warehouseRepository.save(w);

        // Automatically create a root VIEW location and default INTERNAL Stock location
        StockLocation root = new StockLocation();
        root.setName(saved.getShortName());
        root.setFullName(saved.getShortName());
        root.setWarehouse(saved);
        root.setLocationType(LocationType.VIEW);
        root.setActive(true);
        StockLocation savedRoot = locationRepository.save(root);

        StockLocation stock = new StockLocation();
        stock.setName("Stock");
        stock.setFullName(saved.getShortName() + "/Stock");
        stock.setWarehouse(saved);
        stock.setParent(savedRoot);
        stock.setLocationType(LocationType.INTERNAL);
        stock.setActive(true);
        locationRepository.save(stock);

        return toDto(saved);
    }

    @Transactional
    public Optional<WarehouseDto> update(Long id, WarehouseDto dto) {
        return warehouseRepository.findById(id).map(w -> {
            w.setName(dto.name().trim());
            w.setShortName(dto.shortName().trim().toUpperCase());
            w.setCompanyName((dto.companyName() == null || dto.companyName().isBlank()) ? "EthioRP" : dto.companyName().trim());
            w.setAddress(dto.address());
            return toDto(warehouseRepository.save(w));
        });
    }

    @Transactional
    public Optional<WarehouseDto> setActive(Long id, boolean active) {
        return warehouseRepository.findById(id).map(w -> {
            w.setActive(active);
            return toDto(warehouseRepository.save(w));
        });
    }

    private WarehouseDto toDto(Warehouse w) {
        return new WarehouseDto(
            w.getId(),
            w.getName(),
            w.getShortName(),
            w.getCompanyName(),
            w.getAddress(),
            w.isActive()
        );
    }
}
