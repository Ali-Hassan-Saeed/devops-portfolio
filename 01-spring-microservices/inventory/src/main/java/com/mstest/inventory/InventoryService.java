package com.mstest.inventory;

import com.mstest.inventory.exception.InventoryItemNotFoundException;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class InventoryService {

    private final InventoryRepository repository;

    public InventoryService(InventoryRepository repository) {
        this.repository = repository;
    }

    public List<InventoryItemDto> findAll() {
        return repository.findAll().stream().map(this::toDto).toList();
    }

    public InventoryItemDto findBySku(String sku) {
        InventoryItem item = repository.findBySku(sku)
                .orElseThrow(() -> new InventoryItemNotFoundException(sku));
        return toDto(item);
    }

    public InventoryItemDto create(CreateInventoryItemRequest req) {
        InventoryItem saved = repository.save(new InventoryItem(req.sku(), req.quantity()));
        return toDto(saved);
    }

    public InventoryItemDto updateQuantity(String sku, UpdateQuantityRequest req) {
        InventoryItem item = repository.findBySku(sku)
                .orElseThrow(() -> new InventoryItemNotFoundException(sku));
        item.setQuantity(req.quantity());
        return toDto(repository.save(item));
    }

    private InventoryItemDto toDto(InventoryItem i) {
        return new InventoryItemDto(i.getId(), i.getSku(), i.getQuantity());
    }
}