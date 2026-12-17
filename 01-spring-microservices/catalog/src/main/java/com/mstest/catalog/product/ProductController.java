package com.mstest.catalog.product;

import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductService service;
    public ProductController(ProductService service) {
        this.service = service;
    }

    @GetMapping
    public List<ProductDto> findAll() {
        return service.findAll();
    }

    @PostMapping
    public ProductDto create(@RequestBody CreateProductRequest request) {
        return service.create(request);
    }
}