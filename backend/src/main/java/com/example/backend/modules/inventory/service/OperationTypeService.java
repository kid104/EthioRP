package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.OperationTypeDto;
import com.example.backend.modules.inventory.entity.*;
import com.example.backend.modules.inventory.repository.OperationTypeRepository;
import com.example.backend.modules.inventory.repository.StockLocationRepository;
import com.example.backend.modules.inventory.repository.WarehouseRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class OperationTypeService {

    private final OperationTypeRepository opTypeRepository;
    private final WarehouseRepository warehouseRepository;
    private final StockLocationRepository locationRepository;

    public OperationTypeService(
        OperationTypeRepository opTypeRepository,
        WarehouseRepository warehouseRepository,
        StockLocationRepository locationRepository
    ) {
        this.opTypeRepository = opTypeRepository;
        this.warehouseRepository = warehouseRepository;
        this.locationRepository = locationRepository;
    }

    @Transactional(readOnly = true)
    public List<OperationTypeDto> list(boolean archived) {
        List<OperationType> rows = archived
            ? opTypeRepository.findByActiveFalseOrderByNameAsc()
            : opTypeRepository.findByActiveTrueOrderByNameAsc();
        return rows.stream().map(this::toDto).toList();
    }

    @Transactional
    public OperationTypeDto create(OperationTypeDto dto) {
        OperationType ot = new OperationType();
        apply(ot, dto);
        ot.setActive(true);
        return toDto(opTypeRepository.save(ot));
    }

    @Transactional
    public Optional<OperationTypeDto> update(Long id, OperationTypeDto dto) {
        return opTypeRepository.findById(id).map(ot -> {
            apply(ot, dto);
            return toDto(opTypeRepository.save(ot));
        });
    }

    @Transactional
    public Optional<OperationTypeDto> setActive(Long id, boolean active) {
        return opTypeRepository.findById(id).map(ot -> {
            ot.setActive(active);
            return toDto(opTypeRepository.save(ot));
        });
    }

    private void apply(OperationType ot, OperationTypeDto dto) {
        ot.setName(dto.name().trim());
        ot.setSequencePrefix(dto.sequencePrefix() == null || dto.sequencePrefix().isBlank() ? "WH/OP" : dto.sequencePrefix().trim().toUpperCase());
        if (dto.code() != null && !dto.code().isBlank()) {
            ot.setCode(OperationCode.valueOf(dto.code().trim().toUpperCase()));
        }
        if (dto.backorderPolicy() != null && !dto.backorderPolicy().isBlank()) {
            ot.setBackorderPolicy(BackorderPolicy.valueOf(dto.backorderPolicy().trim().toUpperCase()));
        }
        if (dto.reservationMethod() != null && !dto.reservationMethod().isBlank()) {
            ot.setReservationMethod(ReservationMethod.valueOf(dto.reservationMethod().trim().toUpperCase()));
        }
        ot.setWarehouse(dto.warehouseId() != null ? warehouseRepository.findById(dto.warehouseId()).orElse(null) : null);
        ot.setDefaultSourceLocation(dto.defaultSourceLocationId() != null ? locationRepository.findById(dto.defaultSourceLocationId()).orElse(null) : null);
        ot.setDefaultDestinationLocation(dto.defaultDestinationLocationId() != null ? locationRepository.findById(dto.defaultDestinationLocationId()).orElse(null) : null);
    }

    public OperationTypeDto toDto(OperationType ot) {
        return new OperationTypeDto(
            ot.getId(),
            ot.getName(),
            ot.getCode().name(),
            ot.getSequencePrefix(),
            ot.getWarehouse() != null ? ot.getWarehouse().getId() : null,
            ot.getWarehouse() != null ? ot.getWarehouse().getName() : null,
            ot.getDefaultSourceLocation() != null ? ot.getDefaultSourceLocation().getId() : null,
            ot.getDefaultSourceLocation() != null ? ot.getDefaultSourceLocation().getFullName() : null,
            ot.getDefaultDestinationLocation() != null ? ot.getDefaultDestinationLocation().getId() : null,
            ot.getDefaultDestinationLocation() != null ? ot.getDefaultDestinationLocation().getFullName() : null,
            ot.getBackorderPolicy().name(),
            ot.getReservationMethod().name(),
            ot.isActive()
        );
    }
}
