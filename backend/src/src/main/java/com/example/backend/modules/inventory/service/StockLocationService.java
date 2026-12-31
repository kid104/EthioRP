package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.StockLocationDto;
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
public class StockLocationService {

    private final StockLocationRepository locationRepository;
    private final WarehouseRepository warehouseRepository;

    public StockLocationService(
        StockLocationRepository locationRepository,
        WarehouseRepository warehouseRepository
    ) {
        this.locationRepository = locationRepository;
        this.warehouseRepository = warehouseRepository;
    }

    @Transactional(readOnly = true)
    public List<StockLocationDto> list(boolean archived, boolean internalOnly) {
        List<StockLocation> rows;
        if (archived) {
            rows = locationRepository.findByActiveFalseOrderByFullNameAsc();
        } else if (internalOnly) {
            rows = locationRepository.findByLocationTypeAndActiveTrueOrderByFullNameAsc(LocationType.INTERNAL);
        } else {
            rows = locationRepository.findByActiveTrueOrderByFullNameAsc();
        }
        return rows.stream().map(this::toDto).toList();
    }

    @Transactional
    public StockLocationDto create(StockLocationDto dto) {
        StockLocation loc = new StockLocation();
        applyFields(loc, dto);
        loc.setActive(true);
        return toDto(locationRepository.save(loc));
    }

    @Transactional
    public Optional<StockLocationDto> update(Long id, StockLocationDto dto) {
        return locationRepository.findById(id).map(loc -> {
            applyFields(loc, dto);
            return toDto(locationRepository.save(loc));
        });
    }

    @Transactional
    public Optional<StockLocationDto> setActive(Long id, boolean active) {
        return locationRepository.findById(id).map(loc -> {
            loc.setActive(active);
            return toDto(locationRepository.save(loc));
        });
    }

    private void applyFields(StockLocation loc, StockLocationDto dto) {
        String cleanName = dto.name().trim();
        loc.setName(cleanName);

        Warehouse wh = dto.warehouseId() != null
            ? warehouseRepository.findById(dto.warehouseId()).orElse(null)
            : null;
        loc.setWarehouse(wh);

        StockLocation parent = dto.parentId() != null
            ? locationRepository.findById(dto.parentId()).orElse(null)
            : null;
        loc.setParent(parent);

        String fullName = parent != null
            ? parent.getFullName() + "/" + cleanName
            : (wh != null ? wh.getShortName() + "/" + cleanName : cleanName);
        loc.setFullName(fullName);

        LocationType type = LocationType.INTERNAL;
        if (dto.locationType() != null && !dto.locationType().isBlank()) {
            try {
                type = LocationType.valueOf(dto.locationType().trim().toUpperCase());
            } catch (IllegalArgumentException ignored) {}
        }
        loc.setLocationType(type);
        loc.setScrapLocation(dto.scrapLocation());
        loc.setReturnLocation(dto.returnLocation());
        loc.setBarcode(dto.barcode());
    }

    private StockLocationDto toDto(StockLocation l) {
        return new StockLocationDto(
            l.getId(),
            l.getName(),
            l.getFullName(),
            l.getWarehouse() != null ? l.getWarehouse().getId() : null,
            l.getWarehouse() != null ? l.getWarehouse().getName() : null,
            l.getParent() != null ? l.getParent().getId() : null,
            l.getParent() != null ? l.getParent().getFullName() : null,
            l.getLocationType().name(),
            l.isScrapLocation(),
            l.isReturnLocation(),
            l.getBarcode(),
            l.isActive()
        );
    }
}
