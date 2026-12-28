package com.example.backend.modules.purchase.service;

import com.example.backend.modules.contacts.entity.Contact;
import com.example.backend.modules.contacts.repository.ContactRepository;
import com.example.backend.modules.inventory.entity.OperationCode;
import com.example.backend.modules.inventory.entity.OperationType;
import com.example.backend.modules.inventory.entity.Product;
import com.example.backend.modules.inventory.entity.StockLocation;
import com.example.backend.modules.inventory.entity.StockMove;
import com.example.backend.modules.inventory.entity.StockTransfer;
import com.example.backend.modules.inventory.entity.TransferState;
import com.example.backend.modules.inventory.repository.OperationTypeRepository;
import com.example.backend.modules.inventory.repository.ProductRepository;
import com.example.backend.modules.inventory.repository.StockLocationRepository;
import com.example.backend.modules.inventory.repository.StockTransferRepository;
import com.example.backend.modules.purchase.dto.*;
import com.example.backend.modules.purchase.entity.*;
import com.example.backend.modules.purchase.repository.PurchaseOrderRepository;
import com.example.backend.modules.purchase.repository.VendorPricelistRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class PurchaseService {

    private final PurchaseOrderRepository orderRepo;
    private final VendorPricelistRepository pricelistRepo;
    private final ContactRepository contactRepo;
    private final ProductRepository productRepo;
    private final OperationTypeRepository operationTypeRepo;
    private final StockLocationRepository locationRepo;
    private final StockTransferRepository transferRepo;

    public PurchaseService(
        PurchaseOrderRepository orderRepo,
        VendorPricelistRepository pricelistRepo,
        ContactRepository contactRepo,
        ProductRepository productRepo,
        OperationTypeRepository operationTypeRepo,
        StockLocationRepository locationRepo,
        StockTransferRepository transferRepo
    ) {
        this.orderRepo = orderRepo;
        this.pricelistRepo = pricelistRepo;
        this.contactRepo = contactRepo;
        this.productRepo = productRepo;
        this.operationTypeRepo = operationTypeRepo;
        this.locationRepo = locationRepo;
        this.transferRepo = transferRepo;
    }

    @Transactional(readOnly = true)
    public List<PurchaseOrderDto> listOrders(boolean ordersOnly, String query) {
        List<PurchaseOrder> rows = ordersOnly
            ? orderRepo.findByStateWithDetails(PurchaseOrderState.PURCHASE_ORDER)
            : orderRepo.findAllWithDetails();

        String q = (query == null) ? "" : query.trim().toLowerCase();
        return rows.stream()
            .filter(p -> q.isEmpty()
                || (p.getReference() != null && p.getReference().toLowerCase().contains(q))
                || (p.getVendor() != null && p.getVendor().getName().toLowerCase().contains(q))
                || (p.getSourceDocument() != null && p.getSourceDocument().toLowerCase().contains(q)))
            .map(this::toDto)
            .toList();
    }

    @Transactional(readOnly = true)
    public Optional<PurchaseOrderDto> getOrder(Long id) {
        return orderRepo.findByIdWithDetails(id).map(this::toDto);
    }

    @Transactional(readOnly = true)
    public PurchaseKpiDto getKpis() {
        List<PurchaseOrder> all = orderRepo.findAllWithDetails();
        Instant now = Instant.now();
        long newRfq = 0, sent = 0, lateRfq = 0, notAck = 0, lateReceipt = 0;
        long totalDays = 0, confirmedCount = 0;

        for (PurchaseOrder p : all) {
            if (p.getState() == PurchaseOrderState.RFQ) newRfq++;
            if (p.getState() == PurchaseOrderState.RFQ_SENT) {
                sent++;
                if (p.isAskConfirmation()) notAck++;
            }
            if ((p.getState() == PurchaseOrderState.RFQ || p.getState() == PurchaseOrderState.RFQ_SENT)
                && p.getOrderDeadline() != null && p.getOrderDeadline().isBefore(now)) {
                lateRfq++;
            }
            if (p.getState() == PurchaseOrderState.PURCHASE_ORDER) {
                confirmedCount++;
                if (p.getExpectedArrival() != null && p.getExpectedArrival().isBefore(now)) {
                    lateReceipt++;
                }
                if (p.getCreatedAt() != null && p.getConfirmationDate() != null) {
                    totalDays += Math.max(0, Duration.between(p.getCreatedAt(), p.getConfirmationDate()).toDays());
                }
            }
        }
        double avgDays = confirmedCount == 0 ? 0.0 : (double) totalDays / confirmedCount;
        return new PurchaseKpiDto(newRfq, sent, lateRfq, notAck, lateReceipt, 0.0, avgDays);
    }

    @Transactional
    public PurchaseOrderDto createOrder(PurchaseOrderDto dto) {
        PurchaseOrder p = new PurchaseOrder();
        p.setReference(generateReference());
        applyFields(p, dto);
        recomputeTotals(p);
        PurchaseOrder saved = orderRepo.save(p);
        return toDto(orderRepo.findByIdWithDetails(saved.getId()).orElse(saved));
    }

    @Transactional
    public Optional<PurchaseOrderDto> updateOrder(Long id, PurchaseOrderDto dto) {
        return orderRepo.findByIdWithDetails(id).map(p -> {
            applyFields(p, dto);
            recomputeTotals(p);
            PurchaseOrder saved = orderRepo.save(p);
            return toDto(orderRepo.findByIdWithDetails(saved.getId()).orElse(saved));
        });
    }

    @Transactional
    public Optional<PurchaseOrderDto> sendRfq(Long id) {
        return orderRepo.findByIdWithDetails(id).map(p -> {
            if (p.getState() == PurchaseOrderState.RFQ) {
                p.setState(PurchaseOrderState.RFQ_SENT);
            }
            PurchaseOrder saved = orderRepo.save(p);
            return toDto(saved);
        });
    }

    @Transactional
    public Optional<PurchaseOrderDto> confirmOrder(Long id) {
        return orderRepo.findByIdWithDetails(id).map(p -> {
            if (p.getState() == PurchaseOrderState.CANCELLED) return toDto(p);
            p.setState(PurchaseOrderState.PURCHASE_ORDER);
            if (p.getConfirmationDate() == null) {
                p.setConfirmationDate(Instant.now());
            }
            // Automatically create incoming Receipt in Inventory if not already created
            if (p.getReceiptTransferId() == null) {
                StockTransfer receipt = createReceiptTransfer(p);
                if (receipt != null) {
                    p.setReceiptTransferId(receipt.getId());
                    p.setReceiptTransferRef(receipt.getReference());
                }
            }
            PurchaseOrder saved = orderRepo.save(p);
            return toDto(saved);
        });
    }

    @Transactional
    public Optional<PurchaseOrderDto> cancelOrder(Long id) {
        return orderRepo.findByIdWithDetails(id).map(p -> {
            p.setState(PurchaseOrderState.CANCELLED);
            return toDto(orderRepo.save(p));
        });
    }

    @Transactional
    public Optional<PurchaseOrderDto> resetToDraft(Long id) {
        return orderRepo.findByIdWithDetails(id).map(p -> {
            p.setState(PurchaseOrderState.RFQ);
            return toDto(orderRepo.save(p));
        });
    }

    @Transactional
    public Optional<PurchaseOrderDto> toggleFavorite(Long id) {
        return orderRepo.findByIdWithDetails(id).map(p -> {
            p.setFavorite(!p.isFavorite());
            return toDto(orderRepo.save(p));
        });
    }

    @Transactional
    public boolean deleteOrder(Long id) {
        if (!orderRepo.existsById(id)) return false;
        orderRepo.deleteById(id);
        return true;
    }

    // Vendor Pricelists
    @Transactional(readOnly = true)
    public List<VendorPricelistDto> listPricelists() {
        return pricelistRepo.findAllWithDetails().stream().map(this::toPricelistDto).toList();
    }

    @Transactional
    public VendorPricelistDto savePricelist(VendorPricelistDto dto) {
        VendorPricelist vp = (dto.id() != null)
            ? pricelistRepo.findById(dto.id()).orElse(new VendorPricelist())
            : new VendorPricelist();

        Contact vendor = contactRepo.findById(dto.vendorId())
            .orElseThrow(() -> new IllegalArgumentException("Vendor not found: " + dto.vendorId()));
        Product product = productRepo.findById(dto.productId())
            .orElseThrow(() -> new IllegalArgumentException("Product not found: " + dto.productId()));

        vp.setVendor(vendor);
        vp.setProduct(product);
        vp.setPrice(dto.price() != null ? dto.price() : BigDecimal.ZERO);
        vp.setMinQuantity(dto.minQuantity() != null ? dto.minQuantity() : BigDecimal.ONE);
        vp.setDeliveryLeadTimeDays(Math.max(0, dto.deliveryLeadTimeDays()));
        vp.setCurrency((dto.currency() == null || dto.currency().isBlank()) ? "ETB" : dto.currency().trim());

        return toPricelistDto(pricelistRepo.save(vp));
    }

    @Transactional
    public void deletePricelist(Long id) {
        pricelistRepo.deleteById(id);
    }

    private void applyFields(PurchaseOrder p, PurchaseOrderDto dto) {
        if (dto.vendorId() != null) {
            p.setVendor(contactRepo.findById(dto.vendorId()).orElse(null));
        } else {
            p.setVendor(null);
        }
        p.setVendorRef(dto.vendorRef());
        p.setCompanyName((dto.companyName() == null || dto.companyName().isBlank()) ? "EthioRP" : dto.companyName().trim());
        p.setBuyerName((dto.buyerName() == null || dto.buyerName().isBlank()) ? "Admin" : dto.buyerName().trim());
        p.setOrderDeadline(dto.orderDeadline());
        p.setExpectedArrival(dto.expectedArrival());
        p.setAskConfirmation(dto.askConfirmation());
        p.setFavorite(dto.favorite());
        p.setSourceDocument(dto.sourceDocument());
        p.setTermsAndConditions(dto.termsAndConditions());

        if (dto.deliverToOperationTypeId() != null) {
            p.setDeliverToOperationType(operationTypeRepo.findById(dto.deliverToOperationTypeId()).orElse(null));
        }
        if (dto.deliverToLocationId() != null) {
            p.setDeliverToLocation(locationRepo.findById(dto.deliverToLocationId()).orElse(null));
        }

        // Replace lines cleanly
        p.getLines().clear();
        if (dto.lines() != null) {
            int seq = 0;
            for (PurchaseOrderLineDto ld : dto.lines()) {
                PurchaseOrderLine line = new PurchaseOrderLine();
                line.setOrder(p);
                line.setLineType((ld.lineType() == null || ld.lineType().isBlank()) ? "PRODUCT" : ld.lineType().trim().toUpperCase());
                line.setDescription(ld.description());
                line.setQuantity(ld.quantity() != null ? ld.quantity() : BigDecimal.ONE);
                line.setReceivedQty(ld.receivedQty() != null ? ld.receivedQty() : BigDecimal.ZERO);
                line.setBilledQty(ld.billedQty() != null ? ld.billedQty() : BigDecimal.ZERO);
                line.setUnitPrice(ld.unitPrice() != null ? ld.unitPrice() : BigDecimal.ZERO);
                line.setTaxPercent(ld.taxPercent() != null ? ld.taxPercent() : BigDecimal.ZERO);
                line.setSequence(seq++);

                if (ld.productId() != null) {
                    Product prod = productRepo.findById(ld.productId()).orElse(null);
                    line.setProduct(prod);
                    if (prod != null && (line.getDescription() == null || line.getDescription().isBlank())) {
                        line.setDescription(prod.getName());
                    }
                    // Auto-fill price from Vendor Pricelist when unit price is 0
                    if (line.getUnitPrice().compareTo(BigDecimal.ZERO) == 0 && p.getVendor() != null && prod != null) {
                        List<VendorPricelist> prices = pricelistRepo.findByVendorAndProduct(p.getVendor().getId(), prod.getId());
                        if (!prices.isEmpty()) {
                            line.setUnitPrice(prices.get(0).getPrice());
                        } else if (prod.getCostPrice() != null) {
                            line.setUnitPrice(prod.getCostPrice());
                        }
                    }
                }

                BigDecimal lineSub = line.getQuantity().multiply(line.getUnitPrice()).setScale(2, RoundingMode.HALF_UP);
                line.setSubtotal("PRODUCT".equals(line.getLineType()) ? lineSub : BigDecimal.ZERO);
                p.getLines().add(line);
            }
        }
    }

    private void recomputeTotals(PurchaseOrder p) {
        BigDecimal untaxed = BigDecimal.ZERO;
        BigDecimal tax = BigDecimal.ZERO;
        for (PurchaseOrderLine l : p.getLines()) {
            if (!"PRODUCT".equals(l.getLineType())) continue;
            untaxed = untaxed.add(l.getSubtotal());
            if (l.getTaxPercent() != null && l.getTaxPercent().compareTo(BigDecimal.ZERO) > 0) {
                tax = tax.add(l.getSubtotal().multiply(l.getTaxPercent()).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP));
            }
        }
        p.setUntaxedTotal(untaxed.setScale(2, RoundingMode.HALF_UP));
        p.setTaxTotal(tax.setScale(2, RoundingMode.HALF_UP));
        p.setTotal(untaxed.add(tax).setScale(2, RoundingMode.HALF_UP));
    }

    private StockTransfer createReceiptTransfer(PurchaseOrder p) {
        OperationType op = p.getDeliverToOperationType();
        if (op == null) {
            op = operationTypeRepo.findByActiveTrueOrderByNameAsc().stream()
                .filter(o -> o.getCode() == OperationCode.INCOMING)
                .findFirst().orElse(null);
        }
        if (op == null) return null;

        StockLocation dest = p.getDeliverToLocation() != null
            ? p.getDeliverToLocation()
            : op.getDefaultDestinationLocation();
        if (dest == null) {
            dest = locationRepo.findByActiveTrueOrderByFullNameAsc().stream()
                .filter(l -> l.getLocationType() == com.example.backend.modules.inventory.entity.LocationType.INTERNAL)
                .findFirst().orElse(null);
        }

        StockLocation src = op.getDefaultSourceLocation();
        if (src == null) {
            src = locationRepo.findByActiveTrueOrderByFullNameAsc().stream()
                .filter(l -> l.getLocationType() == com.example.backend.modules.inventory.entity.LocationType.VENDOR)
                .findFirst().orElse(dest);
        }
        if (dest == null || src == null) return null;

        String ref = "WH/IN/" + p.getReference() + "-" + (System.currentTimeMillis() % 10000);

        StockTransfer t = new StockTransfer();
        t.setReference(ref);
        t.setOperationType(op);
        t.setState(TransferState.READY);
        t.setSourceLocation(src);
        t.setDestinationLocation(dest);
        t.setPartnerName(p.getVendor() != null ? p.getVendor().getName() : null);
        t.setSourceDocument(p.getReference());
        t.setScheduledDate(
                p.getExpectedArrival() != null
                        ? p.getExpectedArrival().atZone(java.time.ZoneId.systemDefault()).toLocalDate()
                        : java.time.LocalDate.now());

        boolean hasMoves = false;
        for (PurchaseOrderLine l : p.getLines()) {
            if (!"PRODUCT".equals(l.getLineType()) || l.getProduct() == null) continue;
            StockMove m = new StockMove();
            m.setTransfer(t);
            m.setProduct(l.getProduct());
            m.setDemandQuantity(l.getQuantity());
            m.setDoneQuantity(BigDecimal.ZERO);
            t.getMoves().add(m);
            hasMoves = true;
        }
        if (!hasMoves) return null;
        return transferRepo.save(t);
    }

    private String generateReference() {
        long next = orderRepo.count() + 1;
        return String.format("P%05d", next);
    }

    private PurchaseOrderDto toDto(PurchaseOrder p) {
        List<PurchaseOrderLineDto> lineDtos = new ArrayList<>();
        if (p.getLines() != null) {
            for (PurchaseOrderLine l : p.getLines()) {
                lineDtos.add(new PurchaseOrderLineDto(
                    l.getId(),
                    l.getProduct() != null ? l.getProduct().getId() : null,
                    l.getProduct() != null ? l.getProduct().getName() : null,
                    l.getLineType(),
                    l.getDescription(),
                    l.getQuantity(),
                    l.getReceivedQty(),
                    l.getBilledQty(),
                    l.getUnitPrice(),
                    l.getTaxPercent(),
                    l.getSubtotal(),
                    l.getSequence()
                ));
            }
        }
        return new PurchaseOrderDto(
            p.getId(),
            p.getReference(),
            p.getVendor() != null ? p.getVendor().getId() : null,
            p.getVendor() != null ? p.getVendor().getName() : null,
            p.getVendorRef(),
            p.getCompanyName(),
            p.getBuyerName(),
            p.getState().name(),
            p.getBillingStatus().name(),
            p.getOrderDeadline(),
            p.getExpectedArrival(),
            p.getConfirmationDate(),
            p.isAskConfirmation(),
            p.isFavorite(),
            p.getSourceDocument(),
            p.getDeliverToOperationType() != null ? p.getDeliverToOperationType().getId() : null,
            p.getDeliverToOperationType() != null ? p.getDeliverToOperationType().getName() : null,
            p.getDeliverToLocation() != null ? p.getDeliverToLocation().getId() : null,
            p.getDeliverToLocation() != null ? p.getDeliverToLocation().getFullName() : null,
            p.getReceiptTransferId(),
            p.getReceiptTransferRef(),
            p.getTermsAndConditions(),
            p.getUntaxedTotal(),
            p.getTaxTotal(),
            p.getTotal(),
            lineDtos
        );
    }

    private VendorPricelistDto toPricelistDto(VendorPricelist vp) {
        return new VendorPricelistDto(
            vp.getId(),
            vp.getVendor().getId(),
            vp.getVendor().getName(),
            vp.getProduct().getId(),
            vp.getProduct().getName(),
            vp.getPrice(),
            vp.getMinQuantity(),
            vp.getDeliveryLeadTimeDays(),
            vp.getCurrency()
        );
    }
}
