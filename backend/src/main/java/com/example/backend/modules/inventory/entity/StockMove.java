package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "inventory_stock_moves")
public class StockMove {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "transfer_id", nullable = false)
    private StockTransfer transfer;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(name = "demand_quantity", nullable = false, precision = 16, scale = 2)
    private BigDecimal demandQuantity = BigDecimal.ZERO;

    @Column(name = "done_quantity", nullable = false, precision = 16, scale = 2)
    private BigDecimal doneQuantity = BigDecimal.ZERO;

    @Column(name = "lot_number", length = 80)
    private String lotNumber;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TransferState state = TransferState.DRAFT;

    @OneToMany(mappedBy = "move", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<StockMoveLine> moveLines = new ArrayList<>();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public StockTransfer getTransfer() { return transfer; }
    public void setTransfer(StockTransfer transfer) { this.transfer = transfer; }

    public Product getProduct() { return product; }
    public void setProduct(Product product) { this.product = product; }

    public BigDecimal getDemandQuantity() { return demandQuantity; }
    public void setDemandQuantity(BigDecimal demandQuantity) { this.demandQuantity = demandQuantity; }

    public BigDecimal getDoneQuantity() { return doneQuantity; }
    public void setDoneQuantity(BigDecimal doneQuantity) { this.doneQuantity = doneQuantity; }

    public String getLotNumber() { return lotNumber; }
    public void setLotNumber(String lotNumber) { this.lotNumber = lotNumber; }

    public TransferState getState() { return state; }
    public void setState(TransferState state) { this.state = state; }

    public List<StockMoveLine> getMoveLines() { return moveLines; }
    public void setMoveLines(List<StockMoveLine> moveLines) { this.moveLines = moveLines; }
}
