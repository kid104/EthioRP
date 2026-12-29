package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "inventory_transfers")
public class StockTransfer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 60)
    private String reference;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "operation_type_id", nullable = false)
    private OperationType operationType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "source_location_id")
    private StockLocation sourceLocation;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "destination_location_id")
    private StockLocation destinationLocation;

    @Column(name = "partner_name", length = 160)
    private String partnerName;

    @Column(name = "source_document", length = 120)
    private String sourceDocument;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TransferState state = TransferState.DRAFT;

    @Column(name = "scheduled_date")
    private LocalDate scheduledDate = LocalDate.now();

    @Column(name = "done_at")
    private Instant doneAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "backorder_of_id")
    private StockTransfer backorderOf;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @OneToMany(mappedBy = "transfer", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<StockMove> moves = new ArrayList<>();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getReference() { return reference; }
    public void setReference(String reference) { this.reference = reference; }

    public OperationType getOperationType() { return operationType; }
    public void setOperationType(OperationType operationType) { this.operationType = operationType; }

    public StockLocation getSourceLocation() { return sourceLocation; }
    public void setSourceLocation(StockLocation sourceLocation) { this.sourceLocation = sourceLocation; }

    public StockLocation getDestinationLocation() { return destinationLocation; }
    public void setDestinationLocation(StockLocation destinationLocation) { this.destinationLocation = destinationLocation; }

    public String getPartnerName() { return partnerName; }
    public void setPartnerName(String partnerName) { this.partnerName = partnerName; }

    public String getSourceDocument() { return sourceDocument; }
    public void setSourceDocument(String sourceDocument) { this.sourceDocument = sourceDocument; }

    public TransferState getState() { return state; }
    public void setState(TransferState state) { this.state = state; }

    public LocalDate getScheduledDate() { return scheduledDate; }
    public void setScheduledDate(LocalDate scheduledDate) { this.scheduledDate = scheduledDate; }

    public Instant getDoneAt() { return doneAt; }
    public void setDoneAt(Instant doneAt) { this.doneAt = doneAt; }

    public StockTransfer getBackorderOf() { return backorderOf; }
    public void setBackorderOf(StockTransfer backorderOf) { this.backorderOf = backorderOf; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public List<StockMove> getMoves() { return moves; }
    public void setMoves(List<StockMove> moves) { this.moves = moves; }
}
