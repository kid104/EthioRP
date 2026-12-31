package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "inventory_operation_types")
public class OperationType {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 120)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private OperationCode code = OperationCode.INCOMING;

    @Column(name = "sequence_prefix", nullable = false, length = 20)
    private String sequencePrefix = "WH/IN";

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "warehouse_id")
    private Warehouse warehouse;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_source_location_id")
    private StockLocation defaultSourceLocation;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_destination_location_id")
    private StockLocation defaultDestinationLocation;

    @Enumerated(EnumType.STRING)
    @Column(name = "backorder_policy", nullable = false, length = 20)
    private BackorderPolicy backorderPolicy = BackorderPolicy.ASK;

    @Enumerated(EnumType.STRING)
    @Column(name = "reservation_method", nullable = false, length = 30)
    private ReservationMethod reservationMethod = ReservationMethod.AT_CONFIRMATION;

    @Column(nullable = false)
    private boolean active = true;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public OperationCode getCode() { return code; }
    public void setCode(OperationCode code) { this.code = code; }

    public String getSequencePrefix() { return sequencePrefix; }
    public void setSequencePrefix(String sequencePrefix) { this.sequencePrefix = sequencePrefix; }

    public Warehouse getWarehouse() { return warehouse; }
    public void setWarehouse(Warehouse warehouse) { this.warehouse = warehouse; }

    public StockLocation getDefaultSourceLocation() { return defaultSourceLocation; }
    public void setDefaultSourceLocation(StockLocation defaultSourceLocation) { this.defaultSourceLocation = defaultSourceLocation; }

    public StockLocation getDefaultDestinationLocation() { return defaultDestinationLocation; }
    public void setDefaultDestinationLocation(StockLocation defaultDestinationLocation) { this.defaultDestinationLocation = defaultDestinationLocation; }

    public BackorderPolicy getBackorderPolicy() { return backorderPolicy; }
    public void setBackorderPolicy(BackorderPolicy backorderPolicy) { this.backorderPolicy = backorderPolicy; }

    public ReservationMethod getReservationMethod() { return reservationMethod; }
    public void setReservationMethod(ReservationMethod reservationMethod) { this.reservationMethod = reservationMethod; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}
