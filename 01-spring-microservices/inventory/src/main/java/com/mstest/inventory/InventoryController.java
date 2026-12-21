package com.mstest.inventory;

import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory")
public class InventoryController {

    private final InventoryService service;

    public InventoryController(InventoryService service) {
        this.service = service;
    }

    @GetMapping
    public List<InventoryItemDto> findAll() {
        return service.findAll();
    }

    @GetMapping("/{sku}")
    public InventoryItemDto findBySku(@PathVariable String sku) {
        return service.findBySku(sku);
    }

    @PostMapping
    public InventoryItemDto create(@Valid @RequestBody CreateInventoryItemRequest req) {
        return service.create(req);
    }

    @PutMapping("/{sku}/stock")
    public InventoryItemDto updateQuantity(@PathVariable String sku,
                                           @Valid @RequestBody UpdateQuantityRequest req) {
        return service.updateQuantity(sku, req);
    }
}