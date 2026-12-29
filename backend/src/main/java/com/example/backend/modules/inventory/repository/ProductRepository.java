package com.example.backend.modules.inventory.repository;

import com.example.backend.modules.inventory.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByActiveTrueOrderByFavoriteDescNameAsc();
    List<Product> findByActiveFalseOrderByNameAsc();
}
