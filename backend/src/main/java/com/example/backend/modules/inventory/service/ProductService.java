package com.example.backend.modules.inventory.service;

import com.example.backend.modules.inventory.dto.ProductDto;
import com.example.backend.modules.inventory.entity.Product;
import com.example.backend.modules.inventory.repository.ProductRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
public class ProductService {

    private final ProductRepository repo;

    public ProductService(ProductRepository repo) {
        this.repo = repo;
    }

    @Transactional(readOnly = true)
    public List<ProductDto> listProducts(String query, String category, boolean archived) {
        List<Product> rows = archived
                ? repo.findByActiveFalseOrderByNameAsc()
                : repo.findByActiveTrueOrderByFavoriteDescNameAsc();

        String q = query == null ? "" : query.trim().toLowerCase();
        String cat = category == null ? "" : category.trim().toLowerCase();

        return rows.stream()
                .filter(p -> cat.isEmpty() || "all".equals(cat)
                        || (p.getCategory() != null && p.getCategory().toLowerCase().contains(cat)))
                .filter(p -> q.isEmpty()
                        || contains(p.getName(), q)
                        || contains(p.getInternalRef(), q)
                        || contains(p.getCategory(), q))
                .map(this::toDto)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProductDto getProduct(Long id) {
        return toDto(repo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Product not found: " + id)));
    }

    @Transactional
    public ProductDto saveProduct(Long id, ProductDto dto) {
        Product p = (id == null) ? new Product()
                : repo.findById(id)
                        .orElseThrow(() -> new IllegalArgumentException("Product not found: " + id));

        p.setName(dto.name().trim());
        p.setInternalRef(emptyToNull(dto.internalRef()));
        p.setProductType(dto.productType() == null || dto.productType().isBlank() ? "GOODS" : dto.productType().toUpperCase());
        p.setCanSell(dto.canSell());
        p.setCanPurchase(dto.canPurchase());
        p.setInvoicingPolicy(dto.invoicingPolicy() == null || dto.invoicingPolicy().isBlank()
                ? "Delivered quantities" : dto.invoicingPolicy());
        p.setTrackInventory(dto.trackInventory());
        if (dto.trackInventory() && "GOODS".equalsIgnoreCase(p.getProductType())) {
            String tm = dto.trackingMethod();
            p.setTrackingMethod((tm == null || tm.isBlank()) ? "BY_QUANTITY" : tm.toUpperCase());
        } else {
            p.setTrackingMethod(null);
        }
        p.setSalesPrice(dto.salesPrice() == null ? BigDecimal.ZERO : dto.salesPrice());
        p.setCostPrice(dto.costPrice() == null ? BigDecimal.ZERO : dto.costPrice());
        p.setQuantityOnHand(dto.quantityOnHand() == null ? BigDecimal.ZERO : dto.quantityOnHand());
        p.setSalesTaxes(emptyToNull(dto.salesTaxes()));
        p.setPurchaseTaxes(emptyToNull(dto.purchaseTaxes()));
        p.setCategory(emptyToNull(dto.category()));
        p.setCompanyName(emptyToNull(dto.companyName()));
        p.setImageUrl(emptyToNull(dto.imageUrl()));
        p.setInternalNotes(emptyToNull(dto.internalNotes()));
        p.setFavorite(dto.favorite());
        p.setVariantCount(Math.max(1, dto.variantCount()));
        p.setActive(id == null ? true : dto.active());

        return toDto(repo.save(p));
    }

    @Transactional
    public ProductDto toggleFavorite(Long id) {
        Product p = repo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Product not found: " + id));
        p.setFavorite(!p.isFavorite());
        return toDto(repo.save(p));
    }

    @Transactional
    public ProductDto setActive(Long id, boolean active) {
        Product p = repo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Product not found: " + id));
        p.setActive(active);
        return toDto(repo.save(p));
    }

    @Transactional
    public void deletePermanently(Long id) {
        if (!repo.existsById(id)) {
            throw new IllegalArgumentException("Product not found: " + id);
        }
        repo.deleteById(id);
    }

    private boolean contains(String v, String q) {
        return v != null && v.toLowerCase().contains(q);
    }

    private String emptyToNull(String v) {
        return (v == null || v.trim().isEmpty()) ? null : v.trim();
    }

    private ProductDto toDto(Product p) {
        return new ProductDto(
                p.getId(),
                p.getName(),
                p.getInternalRef(),
                p.getProductType(),
                p.isCanSell(),
                p.isCanPurchase(),
                p.getInvoicingPolicy(),
                p.isTrackInventory(),
                p.getTrackingMethod(),
                p.getSalesPrice(),
                p.getCostPrice(),
                p.getQuantityOnHand(),
                p.getSalesTaxes(),
                p.getPurchaseTaxes(),
                p.getCategory(),
                p.getCompanyName(),
                p.getImageUrl(),
                p.getInternalNotes(),
                p.isFavorite(),
                p.getVariantCount(),
                p.isActive()
        );
    }
}
