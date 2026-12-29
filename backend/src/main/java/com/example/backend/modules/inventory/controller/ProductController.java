package com.example.backend.modules.inventory.controller;

import com.example.backend.modules.inventory.dto.ProductDto;
import com.example.backend.modules.inventory.service.ProductService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory/products")
@CrossOrigin(origins = "*")
public class ProductController {

    private final ProductService service;

    public ProductController(ProductService service) {
        this.service = service;
    }

    @GetMapping
    public List<ProductDto> listProducts(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false, defaultValue = "false") boolean archived) {
        return service.listProducts(q, category, archived);
    }

    @GetMapping("/{id}")
    public ProductDto getProduct(@PathVariable Long id) {
        return service.getProduct(id);
    }

    @PostMapping
    public ProductDto createProduct(@RequestBody ProductDto dto) {
        return service.saveProduct(null, dto);
    }

    @PutMapping("/{id}")
    public ProductDto updateProduct(@PathVariable Long id, @RequestBody ProductDto dto) {
        return service.saveProduct(id, dto);
    }

    @PutMapping("/{id}/favorite")
    public ProductDto toggleFavorite(@PathVariable Long id) {
        return service.toggleFavorite(id);
    }

    @PutMapping("/{id}/archive")
    public ProductDto archiveProduct(@PathVariable Long id) {
        return service.setActive(id, false);
    }

    @PutMapping("/{id}/restore")
    public ProductDto restoreProduct(@PathVariable Long id) {
        return service.setActive(id, true);
    }

    @DeleteMapping("/{id}")
    public void deleteProduct(@PathVariable Long id) {
        service.deletePermanently(id);
    }
}
