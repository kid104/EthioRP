package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.*;
import com.example.backend.modules.inventory.entity.*;
import com.example.backend.modules.inventory.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class StockTransferService {

    private final StockTransferRepository transferRepository;
    private final OperationTypeRepository opTypeRepository;
    private final StockLocationRepository locationRepository;
    private final ProductRepository productRepository;
    private final StockQuantRepository quantRepository;
    private final StockMoveLineRepository moveLineRepository;

    public StockTransferService(
        StockTransferRepository transferRepository,
        OperationTypeRepository opTypeRepository,
        StockLocationRepository locationRepository,
        ProductRepository productRepository,
        StockQuantRepository quantRepository,
        StockMoveLineRepository moveLineRepository
    ) {
        this.transferRepository = transferRepository;
        this.opTypeRepository = opTypeRepository;
        this.locationRepository = locationRepository;
        this.productRepository = productRepository;
        this.quantRepository = quantRepository;
        this.moveLineRepository = moveLineRepository;
    }

    @Transactional(readOnly = true)
    public List<OperationOverviewCardDto> getOverview() {
        LocalDate today = LocalDate.now();
        List<OperationType> types = opTypeRepository.findByActiveTrueOrderByNameAsc();
        List<OperationOverviewCardDto> cards = new ArrayList<>();
        for (OperationType ot : types) {
            List<StockTransfer> activeTransfers = transferRepository.findFiltered(ot.getId(), null)
                .stream()
                .filter(t -> t.getState() != TransferState.DONE && t.getState() != TransferState.CANCELLED)
                .toList();
            long late = activeTransfers.stream().filter(t -> t.getScheduledDate() != null && t.getScheduledDate().isBefore(today)).count();
            long dueToday = activeTransfers.stream().filter(t -> today.equals(t.getScheduledDate())).count();
            long future = activeTransfers.stream().filter(t -> t.getScheduledDate() != null && t.getScheduledDate().isAfter(today)).count();
            cards.add(new OperationOverviewCardDto(
                ot.getId(),
                ot.getName(),
                ot.getCode().name(),
                ot.getWarehouse() != null ? ot.getWarehouse().getName() : null,
                activeTransfers.size(),
                late,
                dueToday,
                future
            ));
        }
        return cards;
    }

    @Transactional(readOnly = true)
    public List<StockTransferDto> listTransfers(Long operationTypeId, String state) {
        TransferState st = null;
        if (state != null && !state.isBlank()) {
            st = TransferState.valueOf(state.trim().toUpperCase());
        }
        return transferRepository.findFiltered(operationTypeId, st).stream().map(this::toDto).toList();
    }

    @Transactional(readOnly = true)
    public List<StockMoveLineDto> listMoveHistory(Long productId) {
        return moveLineRepository.findHistory(productId).stream()
            .map(ml -> new StockMoveLineDto(
                ml.getId(),
                ml.getReference(),
                ml.getProduct().getId(),
                ml.getProduct().getName(),
                ml.getSourceLocation() != null ? ml.getSourceLocation().getFullName() : "Virtual",
                ml.getDestinationLocation() != null ? ml.getDestinationLocation().getFullName() : "Virtual",
                ml.getLotNumber(),
                ml.getQuantity(),
                ml.getState().name(),
                ml.getRecordedAt()
            ))
            .toList();
    }

    @Transactional
    public StockTransferDto create(StockTransferDto dto) {
        OperationType ot = opTypeRepository.findById(dto.operationTypeId())
            .orElseThrow(() -> new IllegalArgumentException("Operation type not found: " + dto.operationTypeId()));

        StockTransfer t = new StockTransfer();
        long nextSeq = transferRepository.countByOperationTypeId(ot.getId()) + 1;
        t.setReference(String.format("%s/%05d", ot.getSequencePrefix(), nextSeq));
        t.setOperationType(ot);
        t.setSourceLocation(dto.sourceLocationId() != null
            ? locationRepository.findById(dto.sourceLocationId()).orElse(ot.getDefaultSourceLocation())
            : ot.getDefaultSourceLocation());
        t.setDestinationLocation(dto.destinationLocationId() != null
            ? locationRepository.findById(dto.destinationLocationId()).orElse(ot.getDefaultDestinationLocation())
            : ot.getDefaultDestinationLocation());
        t.setPartnerName(dto.partnerName());
        t.setSourceDocument(dto.sourceDocument());
        t.setScheduledDate(dto.scheduledDate() != null ? dto.scheduledDate() : LocalDate.now());
        t.setState(TransferState.READY);

        if (dto.moves() != null) {
            for (StockMoveDto md : dto.moves()) {
                Product p = productRepository.findById(md.productId())
                    .orElseThrow(() -> new IllegalArgumentException("Product not found: " + md.productId()));
                StockMove m = new StockMove();
                m.setTransfer(t);
                m.setProduct(p);
                BigDecimal demand = md.demandQuantity() != null ? md.demandQuantity() : BigDecimal.ZERO;
                m.setDemandQuantity(demand);
                m.setDoneQuantity(md.doneQuantity() != null ? md.doneQuantity() : demand);
                m.setLotNumber(md.lotNumber());
                m.setState(TransferState.READY);
                t.getMoves().add(m);
            }
        }

        return toDto(transferRepository.save(t));
    }

    @Transactional
    public Optional<StockTransferDto> update(Long id, StockTransferDto dto) {
        return transferRepository.findById(id).map(t -> {
            if (t.getState() == TransferState.DONE || t.getState() == TransferState.CANCELLED) {
                throw new IllegalStateException("Cannot edit a completed or cancelled transfer.");
            }
            if (dto.sourceLocationId() != null) {
                t.setSourceLocation(locationRepository.findById(dto.sourceLocationId()).orElse(t.getSourceLocation()));
            }
            if (dto.destinationLocationId() != null) {
                t.setDestinationLocation(locationRepository.findById(dto.destinationLocationId()).orElse(t.getDestinationLocation()));
            }
            t.setPartnerName(dto.partnerName());
            t.setSourceDocument(dto.sourceDocument());
            if (dto.scheduledDate() != null) {
                t.setScheduledDate(dto.scheduledDate());
            }
            t.getMoves().clear();
            if (dto.moves() != null) {
                for (StockMoveDto md : dto.moves()) {
                    Product p = productRepository.findById(md.productId())
                        .orElseThrow(() -> new IllegalArgumentException("Product not found: " + md.productId()));
                    StockMove m = new StockMove();
                    m.setTransfer(t);
                    m.setProduct(p);
                    BigDecimal demand = md.demandQuantity() != null ? md.demandQuantity() : BigDecimal.ZERO;
                    m.setDemandQuantity(demand);
                    m.setDoneQuantity(md.doneQuantity() != null ? md.doneQuantity() : BigDecimal.ZERO);
                    m.setLotNumber(md.lotNumber());
                    m.setState(t.getState());
                    t.getMoves().add(m);
                }
            }
            return toDto(transferRepository.save(t));
        });
    }

    @Transactional
    public ValidateTransferResponse validate(Long id, Boolean explicitCreateBackorder) {
        StockTransfer t = transferRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Transfer not found: " + id));
        if (t.getState() == TransferState.DONE) {
            return new ValidateTransferResponse(toDto(t), null, false);
        }

        // Check for shortfall (done < demand)
        List<StockMove> shortMoves = t.getMoves().stream()
            .filter(m -> m.getDoneQuantity().compareTo(m.getDemandQuantity()) < 0)
            .toList();

        boolean hasShortfall = !shortMoves.isEmpty();
        BackorderPolicy policy = t.getOperationType().getBackorderPolicy();
        boolean shouldCreateBackorder = false;

        if (hasShortfall) {
            if (explicitCreateBackorder == null) {
                if (policy == BackorderPolicy.ASK) {
                    return new ValidateTransferResponse(toDto(t), null, true);
                }
                shouldCreateBackorder = (policy == BackorderPolicy.ALWAYS);
            } else {
                shouldCreateBackorder = explicitCreateBackorder;
            }
        }

        // Execute stock moves & record move lines
        for (StockMove m : t.getMoves()) {
            BigDecimal done = m.getDoneQuantity();
            if (done.compareTo(BigDecimal.ZERO) > 0) {
                StockMoveLine ml = new StockMoveLine();
                ml.setMove(m);
                ml.setProduct(m.getProduct());
                ml.setSourceLocation(t.getSourceLocation());
                ml.setDestinationLocation(t.getDestinationLocation());
                ml.setLotNumber(m.getLotNumber());
                ml.setQuantity(done);
                ml.setState(TransferState.DONE);
                ml.setReference(t.getReference());
                ml.setRecordedAt(Instant.now());
                m.getMoveLines().add(ml);

                // Update StockQuants only for tracked GOODS
                if (m.getProduct().isTrackInventory() && "GOODS".equalsIgnoreCase(m.getProduct().getProductType())) {
                    String lot = (m.getLotNumber() == null || m.getLotNumber().isBlank()) ? "" : m.getLotNumber().trim();
                    if (t.getSourceLocation() != null && t.getSourceLocation().getLocationType() == LocationType.INTERNAL) {
                        adjustQuant(m.getProduct(), t.getSourceLocation(), lot, done.negate());
                    }
                    if (t.getDestinationLocation() != null && t.getDestinationLocation().getLocationType() == LocationType.INTERNAL) {
                        adjustQuant(m.getProduct(), t.getDestinationLocation(), lot, done);
                    }
                    syncProductOnHand(m.getProduct());
                }
            }
            m.setState(TransferState.DONE);
        }

        t.setState(TransferState.DONE);
        t.setDoneAt(Instant.now());
        StockTransfer saved = transferRepository.save(t);

        StockTransferDto backorderDto = null;
        if (shouldCreateBackorder) {
            StockTransfer bo = new StockTransfer();
            long nextSeq = transferRepository.countByOperationTypeId(t.getOperationType().getId()) + 1;
            bo.setReference(String.format("%s/%05d", t.getOperationType().getSequencePrefix(), nextSeq));
            bo.setOperationType(t.getOperationType());
            bo.setSourceLocation(t.getSourceLocation());
            bo.setDestinationLocation(t.getDestinationLocation());
            bo.setPartnerName(t.getPartnerName());
            bo.setSourceDocument(t.getSourceDocument());
            bo.setScheduledDate(t.getScheduledDate());
            bo.setState(TransferState.WAITING);
            bo.setBackorderOf(saved);

            for (StockMove sm : shortMoves) {
                BigDecimal remaining = sm.getDemandQuantity().subtract(sm.getDoneQuantity());
                StockMove boMove = new StockMove();
                boMove.setTransfer(bo);
                boMove.setProduct(sm.getProduct());
                boMove.setDemandQuantity(remaining);
                boMove.setDoneQuantity(BigDecimal.ZERO);
                boMove.setState(TransferState.WAITING);
                bo.getMoves().add(boMove);
            }
            backorderDto = toDto(transferRepository.save(bo));
        }

        return new ValidateTransferResponse(toDto(saved), backorderDto, false);
    }

    private void adjustQuant(Product product, StockLocation location, String lot, BigDecimal delta) {
        StockQuant quant = quantRepository
            .findByProductIdAndLocationIdAndLotNumber(product.getId(), location.getId(), lot)
            .orElseGet(() -> {
                StockQuant q = new StockQuant();
                q.setProduct(product);
                q.setLocation(location);
                q.setLotNumber(lot);
                q.setQuantity(BigDecimal.ZERO);
                q.setReservedQuantity(BigDecimal.ZERO);
                return q;
            });
        quant.setQuantity(quant.getQuantity().add(delta));
        quant.setUpdatedAt(Instant.now());
        quantRepository.save(quant);
    }

    private void syncProductOnHand(Product product) {
        BigDecimal total = quantRepository.sumInternalQuantityByProductId(product.getId());
        product.setQuantityOnHand(total != null ? total.doubleValue() : 0.0);
        productRepository.save(product);
    }

    public StockTransferDto toDto(StockTransfer t) {
        List<StockMoveDto> moveDtos = t.getMoves().stream()
            .map(m -> new StockMoveDto(
                m.getId(),
                m.getProduct().getId(),
                m.getProduct().getName(),
                m.getProduct().getProductType(),
                m.getProduct().isTrackInventory(),
                m.getProduct().getTrackingMethod(),
                m.getDemandQuantity(),
                m.getDoneQuantity(),
                m.getLotNumber(),
                m.getState().name()
            ))
            .toList();
        return new StockTransferDto(
            t.getId(),
            t.getReference(),
            t.getOperationType().getId(),
            t.getOperationType().getName(),
            t.getOperationType().getCode().name(),
            t.getOperationType().getBackorderPolicy().name(),
            t.getSourceLocation() != null ? t.getSourceLocation().getId() : null,
            t.getSourceLocation() != null ? t.getSourceLocation().getFullName() : null,
            t.getDestinationLocation() != null ? t.getDestinationLocation().getId() : null,
            t.getDestinationLocation() != null ? t.getDestinationLocation().getFullName() : null,
            t.getPartnerName(),
            t.getSourceDocument(),
            t.getState().name(),
            t.getScheduledDate(),
            t.getDoneAt(),
            t.getBackorderOf() != null ? t.getBackorderOf().getId() : null,
            t.getBackorderOf() != null ? t.getBackorderOf().getReference() : null,
            moveDtos
        );
    }
}
