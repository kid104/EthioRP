package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "inventory_stock_move_lines")
public class StockMoveLine {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "move_id", nullable = false)
    private StockMove move;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "source_location_id")
    private StockLocation sourceLocation;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "destination_location_id")
    private StockLocation destinationLocation;

    @Column(name = "lot_number", length = 80)
    private String lotNumber;

    @Column(nullable = false, precision = 16, scale = 2)
    private BigDecimal quantity = BigDecimal.ZERO;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TransferState state = TransferState.DONE;

    @Column(name = "reference", length = 60)
    private String reference;

    @Column(name = "recorded_at", nullable = false)
    private Instant recordedAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public StockMove getMove() { return move; }
    public void setMove(StockMove move) { this.move = move; }

    public Product getProduct() { return product; }
    public void setProduct(Product product) { this.product = product; }

    public StockLocation getSourceLocation() { return sourceLocation; }
    public void setSourceLocation(StockLocation sourceLocation) { this.sourceLocation = sourceLocation; }

    public StockLocation getDestinationLocation() { return destinationLocation; }
    public void setDestinationLocation(StockLocation destinationLocation) { this.destinationLocation = destinationLocation; }

    public String getLotNumber() { return lotNumber; }
    public void setLotNumber(String lotNumber) { this.lotNumber = lotNumber; }

    public BigDecimal getQuantity() { return quantity; }
    public void setQuantity(BigDecimal quantity) { this.quantity = quantity; }

    public TransferState getState() { return state; }
    public void setState(TransferState state) { this.state = state; }

    public String getReference() { return reference; }
    public void setReference(String reference) { this.reference = reference; }

    public Instant getRecordedAt() { return recordedAt; }
    public void setRecordedAt(Instant recordedAt) { this.recordedAt = recordedAt; }
}
