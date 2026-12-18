package com.mstest.catalog.product;

import com.mstest.catalog.exception.ProductNotFoundException;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class ProductService {

    private final ProductRepository repository;

    public ProductService(ProductRepository repository) {
        this.repository = repository;
    }

    public List<ProductDto> findAll() {
        return repository.findAll()
                .stream()
                .map(this::toDto)
                .toList();
    }
    public ProductDto findById(Long id) {
        Product product = repository.findById(id)
                .orElseThrow(() -> new ProductNotFoundException(id));
        return toDto(product);
    }

    public ProductDto create(CreateProductRequest request) {
        Product product = new Product(
                request.sku(),
                request.name(),
                request.description(),
                request.price()
        );
        Product saved = repository.save(product);
        return toDto(saved);
    }

    private ProductDto toDto(Product p) {
        return new ProductDto(
                p.getId(),
                p.getSku(),
                p.getName(),
                p.getDescription(),
                p.getPrice()
        );
    }
}