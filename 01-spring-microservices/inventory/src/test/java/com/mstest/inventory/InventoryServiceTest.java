package com.mstest.inventory;

import com.mstest.inventory.exception.InventoryItemNotFoundException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class InventoryServiceTest {

    @Mock
    private InventoryRepository repository;

    @InjectMocks
    private InventoryService service;

    @Test
    void findBySku_returnsDto_whenExists() {
        when(repository.findBySku("SKU-1"))
                .thenReturn(Optional.of(new InventoryItem("SKU-1", 5)));

        InventoryItemDto dto = service.findBySku("SKU-1");

        assertEquals("SKU-1", dto.sku());
        assertEquals(5, dto.quantity());
    }

    @Test
    void findBySku_throws_whenMissing() {
        when(repository.findBySku("NOPE")).thenReturn(Optional.empty());
        assertThrows(InventoryItemNotFoundException.class, () -> service.findBySku("NOPE"));
    }
}