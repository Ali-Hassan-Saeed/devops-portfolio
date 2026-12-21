package com.mstest.catalog.product;

import com.mstest.catalog.exception.ProductNotFoundException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ProductServiceTest {

    @Mock
    private ProductRepository repository;

    @InjectMocks
    private ProductService service;

    @Test
    void findById_returnsDto_whenProductExists() {
        Product product = new Product("SKU-1", "Widget", "desc", new BigDecimal("9.99"));
        when(repository.findById(1L)).thenReturn(Optional.of(product));

        ProductDto dto = service.findById(1L);

        assertEquals("SKU-1", dto.sku());
        assertEquals("Widget", dto.name());
        assertEquals(new BigDecimal("9.99"), dto.price());
    }

    @Test
    void findById_throws_whenProductMissing() {
        when(repository.findById(99L)).thenReturn(Optional.empty());

        assertThrows(ProductNotFoundException.class, () -> service.findById(99L));
    }
}