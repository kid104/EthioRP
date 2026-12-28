package com.example.backend.modules.purchase.entity;

import com.example.backend.modules.contacts.entity.Contact;
import com.example.backend.modules.inventory.entity.OperationType;
import com.example.backend.modules.inventory.entity.StockLocation;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "purchase_orders")
public class PurchaseOrder {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 40)
    private String reference;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "vendor_id")
    private Contact vendor;

    @Column(name = "vendor_ref", length = 120)
    private String vendorRef;

    @Column(name = "company_name", length = 120)
    private String companyName = "EthioRP";

    @Column(name = "buyer_name", length = 120)
    private String buyerName = "Admin";

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private PurchaseOrderState state = PurchaseOrderState.RFQ;

    @Enumerated(EnumType.STRING)
    @Column(name = "billing_status", nullable = false, length = 30)
    private BillingStatus billingStatus = BillingStatus.NOTHING_TO_BILL;

    @Column(name = "order_deadline")
    private Instant orderDeadline;

    @Column(name = "expected_arrival")
    private Instant expectedArrival;

    @Column(name = "confirmation_date")
    private Instant confirmationDate;

    @Column(name = "ask_confirmation", nullable = false)
    private boolean askConfirmation = false;

    @Column(name = "is_favorite", nullable = false)
    private boolean favorite = false;

    @Column(name = "source_document", length = 120)
    private String sourceDocument;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "deliver_to_operation_type_id")
    private OperationType deliverToOperationType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "deliver_to_location_id")
    private StockLocation deliverToLocation;

    @Column(name = "receipt_transfer_id")
    private Long receiptTransferId;

    @Column(name = "receipt_transfer_ref", length = 60)
    private String receiptTransferRef;

    @Column(name = "terms_and_conditions", columnDefinition = "TEXT")
    private String termsAndConditions;

    @Column(name = "untaxed_total", nullable = false, precision = 14, scale = 2)
    private BigDecimal untaxedTotal = BigDecimal.ZERO;

    @Column(name = "tax_total", nullable = false, precision = 14, scale = 2)
    private BigDecimal taxTotal = BigDecimal.ZERO;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal total = BigDecimal.ZERO;

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sequence ASC, id ASC")
    private List<PurchaseOrderLine> lines = new ArrayList<>();

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    @PreUpdate
    public void onUpdate() {
        this.updatedAt = Instant.now();
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getReference() { return reference; }
    public void setReference(String reference) { this.reference = reference; }

    public Contact getVendor() { return vendor; }
    public void setVendor(Contact vendor) { this.vendor = vendor; }

    public String getVendorRef() { return vendorRef; }
    public void setVendorRef(String vendorRef) { this.vendorRef = vendorRef; }

    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }

    public String getBuyerName() { return buyerName; }
    public void setBuyerName(String buyerName) { this.buyerName = buyerName; }

    public PurchaseOrderState getState() { return state; }
    public void setState(PurchaseOrderState state) { this.state = state; }

    public BillingStatus getBillingStatus() { return billingStatus; }
    public void setBillingStatus(BillingStatus billingStatus) { this.billingStatus = billingStatus; }

    public Instant getOrderDeadline() { return orderDeadline; }
    public void setOrderDeadline(Instant orderDeadline) { this.orderDeadline = orderDeadline; }

    public Instant getExpectedArrival() { return expectedArrival; }
    public void setExpectedArrival(Instant expectedArrival) { this.expectedArrival = expectedArrival; }

    public Instant getConfirmationDate() { return confirmationDate; }
    public void setConfirmationDate(Instant confirmationDate) { this.confirmationDate = confirmationDate; }

    public boolean isAskConfirmation() { return askConfirmation; }
    public void setAskConfirmation(boolean askConfirmation) { this.askConfirmation = askConfirmation; }

    public boolean isFavorite() { return favorite; }
    public void setFavorite(boolean favorite) { this.favorite = favorite; }

    public String getSourceDocument() { return sourceDocument; }
    public void setSourceDocument(String sourceDocument) { this.sourceDocument = sourceDocument; }

    public OperationType getDeliverToOperationType() { return deliverToOperationType; }
    public void setDeliverToOperationType(OperationType deliverToOperationType) { this.deliverToOperationType = deliverToOperationType; }

    public StockLocation getDeliverToLocation() { return deliverToLocation; }
    public void setDeliverToLocation(StockLocation deliverToLocation) { this.deliverToLocation = deliverToLocation; }

    public Long getReceiptTransferId() { return receiptTransferId; }
    public void setReceiptTransferId(Long receiptTransferId) { this.receiptTransferId = receiptTransferId; }

    public String getReceiptTransferRef() { return receiptTransferRef; }
    public void setReceiptTransferRef(String receiptTransferRef) { this.receiptTransferRef = receiptTransferRef; }

    public String getTermsAndConditions() { return termsAndConditions; }
    public void setTermsAndConditions(String termsAndConditions) { this.termsAndConditions = termsAndConditions; }

    public BigDecimal getUntaxedTotal() { return untaxedTotal; }
    public void setUntaxedTotal(BigDecimal untaxedTotal) { this.untaxedTotal = untaxedTotal; }

    public BigDecimal getTaxTotal() { return taxTotal; }
    public void setTaxTotal(BigDecimal taxTotal) { this.taxTotal = taxTotal; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public List<PurchaseOrderLine> getLines() { return lines; }
    public void setLines(List<PurchaseOrderLine> lines) { this.lines = lines; }

    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
