package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "inventory_locations")
public class StockLocation {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String name;

    @Column(name = "full_name", nullable = false, length = 255)
    private String fullName;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "warehouse_id")
    private Warehouse warehouse;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private StockLocation parent;

    @Enumerated(EnumType.STRING)
    @Column(name = "location_type", nullable = false, length = 30)
    private LocationType locationType = LocationType.INTERNAL;

    @Column(name = "is_scrap_location", nullable = false)
    private boolean scrapLocation = false;

    @Column(name = "is_return_location", nullable = false)
    private boolean returnLocation = false;

    @Column(length = 80)
    private String barcode;

    @Column(nullable = false)
    private boolean active = true;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public Warehouse getWarehouse() { return warehouse; }
    public void setWarehouse(Warehouse warehouse) { this.warehouse = warehouse; }

    public StockLocation getParent() { return parent; }
    public void setParent(StockLocation parent) { this.parent = parent; }

    public LocationType getLocationType() { return locationType; }
    public void setLocationType(LocationType locationType) { this.locationType = locationType; }

    public boolean isScrapLocation() { return scrapLocation; }
    public void setScrapLocation(boolean scrapLocation) { this.scrapLocation = scrapLocation; }

    public boolean isReturnLocation() { return returnLocation; }
    public void setReturnLocation(boolean returnLocation) { this.returnLocation = returnLocation; }

    public String getBarcode() { return barcode; }
    public void setBarcode(String barcode) { this.barcode = barcode; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}
