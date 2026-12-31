package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.ReorderingRuleDto;
import com.example.backend.modules.inventory.dto.StockTransferDto;
import com.example.backend.modules.inventory.entity.*;
import com.example.backend.modules.inventory.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Service
public class ReorderingRuleService {

    private final ReorderingRuleRepository ruleRepository;
    private final ProductRepository productRepository;
    private final StockLocationRepository locationRepository;
    private final OperationTypeRepository opTypeRepository;
    private final StockTransferRepository transferRepository;

    public ReorderingRuleService(
        ReorderingRuleRepository ruleRepository,
        ProductRepository productRepository,
        StockLocationRepository locationRepository,
        OperationTypeRepository opTypeRepository,
        StockTransferRepository transferRepository
    ) {
        this.ruleRepository = ruleRepository;
        this.productRepository = productRepository;
        this.locationRepository = locationRepository;
        this.opTypeRepository = opTypeRepository;
        this.transferRepository = transferRepository;
    }

    @Transactional(readOnly = true)
    public List<ReorderingRuleDto> list(boolean archived) {
        List<ReorderingRule> rows = archived
            ? ruleRepository.findAllArchived()
            : ruleRepository.findAllActive();
        return rows.stream().map(this::toDto).toList();
    }

    @Transactional
    public ReorderingRuleDto create(ReorderingRuleDto dto) {
        ReorderingRule rule = new ReorderingRule();
        apply(rule, dto);
        rule.setActive(true);
        return toDto(ruleRepository.save(rule));
    }

    @Transactional
    public Optional<ReorderingRuleDto> update(Long id, ReorderingRuleDto dto) {
        return ruleRepository.findById(id).map(rule -> {
            apply(rule, dto);
            rule.setUpdatedAt(Instant.now());
            return toDto(ruleRepository.save(rule));
        });
    }

    @Transactional
    public Optional<ReorderingRuleDto> setActive(Long id, boolean active) {
        return ruleRepository.findById(id).map(rule -> {
            rule.setActive(active);
            rule.setUpdatedAt(Instant.now());
            return toDto(ruleRepository.save(rule));
        });
    }

    @Transactional
    public StockTransferDto orderReplenishment(Long ruleId, BigDecimal overrideQty) {
        ReorderingRule rule = ruleRepository.findById(ruleId)
            .orElseThrow(() -> new IllegalArgumentException("Reordering rule not found: " + ruleId));

        if ("BUY".equalsIgnoreCase(rule.getRoute()) &&
            (rule.getPreferredVendor() == null || rule.getPreferredVendor().isBlank() || rule.getVendorPrice() == null)) {
            throw new IllegalStateException("Please set a preferred vendor and vendor price before ordering.");
        }

        BigDecimal qty = (overrideQty != null && overrideQty.compareTo(BigDecimal.ZERO) > 0)
            ? overrideQty
           : computeToOrder(
    rule,
    rule.getProduct().getQuantityOnHand() != null
        ? rule.getProduct().getQuantityOnHand()
        : BigDecimal.ZERO
);
        if (qty.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalStateException("Order quantity must be greater than zero.");
        }

        OperationType receiptType = opTypeRepository.findByActiveTrueOrderByNameAsc().stream()
            .filter(ot -> ot.getCode() == OperationCode.INCOMING)
            .findFirst()
            .orElseThrow(() -> new IllegalStateException("No incoming (Receipts) operation type configured."));

        StockTransfer transfer = new StockTransfer();
        long nextSeq = transferRepository.countByOperationTypeId(receiptType.getId()) + 1;
        transfer.setReference(String.format("%s/%05d", receiptType.getSequencePrefix(), nextSeq));
        transfer.setOperationType(receiptType);
        transfer.setSourceLocation(receiptType.getDefaultSourceLocation());
        transfer.setDestinationLocation(
            rule.getLocation() != null ? rule.getLocation() : receiptType.getDefaultDestinationLocation()
        );
        transfer.setPartnerName(rule.getPreferredVendor());
        transfer.setSourceDocument("REPLENISH/" + rule.getId());
        transfer.setScheduledDate(LocalDate.now());
        transfer.setState(TransferState.READY);

        StockMove move = new StockMove();
        move.setTransfer(transfer);
        move.setProduct(rule.getProduct());
        move.setDemandQuantity(qty);
        move.setDoneQuantity(qty);
        move.setState(TransferState.READY);
        transfer.getMoves().add(move);

        StockTransfer saved = transferRepository.save(transfer);
        return new StockTransferDto(
            saved.getId(),
            saved.getReference(),
            saved.getOperationType().getId(),
            saved.getOperationType().getName(),
            saved.getOperationType().getCode().name(),
            saved.getOperationType().getBackorderPolicy().name(),
            saved.getSourceLocation() != null ? saved.getSourceLocation().getId() : null,
            saved.getSourceLocation() != null ? saved.getSourceLocation().getFullName() : null,
            saved.getDestinationLocation() != null ? saved.getDestinationLocation().getId() : null,
            saved.getDestinationLocation() != null ? saved.getDestinationLocation().getFullName() : null,
            saved.getPartnerName(),
            saved.getSourceDocument(),
            saved.getState().name(),
            saved.getScheduledDate(),
            saved.getDoneAt(),
            null,
            null,
            List.of()
        );
    }

    private void apply(ReorderingRule rule, ReorderingRuleDto dto) {
        Product product = productRepository.findById(dto.productId())
            .orElseThrow(() -> new IllegalArgumentException("Product not found: " + dto.productId()));
        rule.setProduct(product);
        rule.setLocation(dto.locationId() != null ? locationRepository.findById(dto.locationId()).orElse(null) : null);

        BigDecimal min = dto.minQty() != null ? dto.minQty() : BigDecimal.ZERO;
        BigDecimal max = dto.maxQty() != null ? dto.maxQty() : min;
        if (max.compareTo(min) < 0) max = min;
        BigDecimal multiple = (dto.multipleQty() != null && dto.multipleQty().compareTo(BigDecimal.ZERO) > 0)
            ? dto.multipleQty()
            : BigDecimal.ONE;

        rule.setMinQty(min);
        rule.setMaxQty(max);
        rule.setMultipleQty(multiple);
        rule.setRoute((dto.route() == null || dto.route().isBlank()) ? "BUY" : dto.route().trim().toUpperCase());
        rule.setPreferredVendor(dto.preferredVendor());
        rule.setVendorPrice(dto.vendorPrice());
        rule.setTriggerMode((dto.triggerMode() == null || dto.triggerMode().isBlank()) ? "MANUAL" : dto.triggerMode().trim().toUpperCase());
    }

    private BigDecimal computeToOrder(ReorderingRule rule, BigDecimal forecasted) {
        if (forecasted.compareTo(rule.getMinQty()) >= 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal needed = rule.getMaxQty().subtract(forecasted);
        BigDecimal mult = rule.getMultipleQty();
        if (mult.compareTo(BigDecimal.ONE) > 0) {
            BigDecimal steps = needed.divide(mult, 0, RoundingMode.CEILING);
            return steps.multiply(mult);
        }
        return needed.max(BigDecimal.ZERO);
    }

    private ReorderingRuleDto toDto(ReorderingRule r) {
       BigDecimal onHand = r.getProduct().getQuantityOnHand() != null
        ? r.getProduct().getQuantityOnHand()
        : BigDecimal.ZERO;
        BigDecimal forecasted = onHand;
        BigDecimal toOrder = computeToOrder(r, forecasted);
        return new ReorderingRuleDto(
            r.getId(),
            r.getProduct().getId(),
            r.getProduct().getName(),
            r.getProduct().getInternalRef(),
            r.getLocation() != null ? r.getLocation().getId() : null,
            r.getLocation() != null ? r.getLocation().getFullName() : "All Internal",
            onHand,
            forecasted,
            r.getMinQty(),
            r.getMaxQty(),
            r.getMultipleQty(),
            toOrder,
            r.getRoute(),
            r.getPreferredVendor(),
            r.getVendorPrice(),
            r.getTriggerMode(),
            r.isActive()
        );
    }
}
