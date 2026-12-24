package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(
    name = "inventory_reordering_rules",
    uniqueConstraints = @UniqueConstraint(
        name = "uk_reorder_prod_loc",
        columnNames = {"product_id", "location_id"}
    )
)
public class ReorderingRule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "location_id")
    private StockLocation location;

    @Column(name = "min_qty", nullable = false, precision = 16, scale = 2)
    private BigDecimal minQty = BigDecimal.ZERO;

    @Column(name = "max_qty", nullable = false, precision = 16, scale = 2)
    private BigDecimal maxQty = BigDecimal.ZERO;

    @Column(name = "multiple_qty", nullable = false, precision = 16, scale = 2)
    private BigDecimal multipleQty = BigDecimal.ONE;

    @Column(name = "route", nullable = false, length = 30)
    private String route = "BUY"; // BUY, MANUFACTURE

    @Column(name = "preferred_vendor", length = 160)
    private String preferredVendor;

    @Column(name = "vendor_price", precision = 16, scale = 2)
    private BigDecimal vendorPrice;

    @Column(name = "trigger_mode", nullable = false, length = 20)
    private String triggerMode = "MANUAL"; // MANUAL (Replenishment), AUTO (Reordering Rule)

    @Column(name = "active", nullable = false)
    private boolean active = true;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Product getProduct() { return product; }
    public void setProduct(Product product) { this.product = product; }

    public StockLocation getLocation() { return location; }
    public void setLocation(StockLocation location) { this.location = location; }

    public BigDecimal getMinQty() { return minQty; }
    public void setMinQty(BigDecimal minQty) { this.minQty = minQty; }

    public BigDecimal getMaxQty() { return maxQty; }
    public void setMaxQty(BigDecimal maxQty) { this.maxQty = maxQty; }

    public BigDecimal getMultipleQty() { return multipleQty; }
    public void setMultipleQty(BigDecimal multipleQty) { this.multipleQty = multipleQty; }

    public String getRoute() { return route; }
    public void setRoute(String route) { this.route = route; }

    public String getPreferredVendor() { return preferredVendor; }
    public void setPreferredVendor(String preferredVendor) { this.preferredVendor = preferredVendor; }

    public BigDecimal getVendorPrice() { return vendorPrice; }
    public void setVendorPrice(BigDecimal vendorPrice) { this.vendorPrice = vendorPrice; }

    public String getTriggerMode() { return triggerMode; }
    public void setTriggerMode(String triggerMode) { this.triggerMode = triggerMode; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
