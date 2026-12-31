package com.example.backend.modules.inventory.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "inventory_products")
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 180)
    private String name;

    @Column(name = "internal_ref", length = 80)
    private String internalRef;

    @Column(name = "product_type", nullable = false, length = 30)
    private String productType = "GOODS"; // GOODS, SERVICE, COMBO

    @Column(name = "can_sell", nullable = false)
    private boolean canSell = true;

    @Column(name = "can_purchase", nullable = false)
    private boolean canPurchase = true;

    @Column(name = "invoicing_policy", length = 80)
    private String invoicingPolicy = "Delivered quantities";

    @Column(name = "track_inventory", nullable = false)
    private boolean trackInventory = true;

    @Column(name = "tracking_method", length = 30)
    private String trackingMethod = "BY_QUANTITY"; // BY_QUANTITY, BY_LOTS, BY_SERIAL

    @Column(name = "sales_price", nullable = false, precision = 12, scale = 2)
    private BigDecimal salesPrice = BigDecimal.ZERO;

    @Column(name = "cost_price", nullable = false, precision = 12, scale = 2)
    private BigDecimal costPrice = BigDecimal.ZERO;

    @Column(name = "quantity_on_hand", nullable = false, precision = 12, scale = 2)
    private BigDecimal quantityOnHand = BigDecimal.ZERO;

    @Column(name = "sales_taxes", length = 120)
    private String salesTaxes;

    @Column(name = "purchase_taxes", length = 120)
    private String purchaseTaxes;

    @Column(length = 120)
    private String category;

    @Column(name = "company_name", length = 120)
    private String companyName;

    @Column(name = "image_url", columnDefinition = "LONGTEXT")
    private String imageUrl;

    @Column(name = "internal_notes", columnDefinition = "TEXT")
    private String internalNotes;

    @Column(nullable = false)
    private boolean favorite = false;

    @Column(name = "variant_count", nullable = false)
    private int variantCount = 1;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @PrePersist
    void onCreate() {
        Instant now = Instant.now();
        this.createdAt = now;
        this.updatedAt = now;
    }

    @PreUpdate
    void onUpdate() {
        this.updatedAt = Instant.now();
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getInternalRef() { return internalRef; }
    public void setInternalRef(String internalRef) { this.internalRef = internalRef; }

    public String getProductType() { return productType; }
    public void setProductType(String productType) { this.productType = productType; }

    public boolean isCanSell() { return canSell; }
    public void setCanSell(boolean canSell) { this.canSell = canSell; }

    public boolean isCanPurchase() { return canPurchase; }
    public void setCanPurchase(boolean canPurchase) { this.canPurchase = canPurchase; }

    public String getInvoicingPolicy() { return invoicingPolicy; }
    public void setInvoicingPolicy(String invoicingPolicy) { this.invoicingPolicy = invoicingPolicy; }

    public boolean isTrackInventory() { return trackInventory; }
    public void setTrackInventory(boolean trackInventory) { this.trackInventory = trackInventory; }

    public String getTrackingMethod() { return trackingMethod; }
    public void setTrackingMethod(String trackingMethod) { this.trackingMethod = trackingMethod; }

    public BigDecimal getSalesPrice() { return salesPrice; }
    public void setSalesPrice(BigDecimal salesPrice) { this.salesPrice = salesPrice; }

    public BigDecimal getCostPrice() { return costPrice; }
    public void setCostPrice(BigDecimal costPrice) { this.costPrice = costPrice; }

    public BigDecimal getQuantityOnHand() { return quantityOnHand; }
    public void setQuantityOnHand(BigDecimal quantityOnHand) { this.quantityOnHand = quantityOnHand; }

    public String getSalesTaxes() { return salesTaxes; }
    public void setSalesTaxes(String salesTaxes) { this.salesTaxes = salesTaxes; }

    public String getPurchaseTaxes() { return purchaseTaxes; }
    public void setPurchaseTaxes(String purchaseTaxes) { this.purchaseTaxes = purchaseTaxes; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getInternalNotes() { return internalNotes; }
    public void setInternalNotes(String internalNotes) { this.internalNotes = internalNotes; }

    public boolean isFavorite() { return favorite; }
    public void setFavorite(boolean favorite) { this.favorite = favorite; }

    public int getVariantCount() { return variantCount; }
    public void setVariantCount(int variantCount) { this.variantCount = variantCount; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}
