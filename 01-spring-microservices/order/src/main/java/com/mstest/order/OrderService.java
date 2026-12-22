package com.mstest.order;

import com.mstest.order.exception.OrderNotFoundException;
import com.mstest.order.exception.OrderRejectedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.HttpClientErrorException;

import java.util.List;

@Service
public class OrderService {

    private final OrderRepository repository;
    private final InventoryClient inventory;

    public OrderService(OrderRepository repository, InventoryClient inventory) {
        this.repository = repository;
        this.inventory = inventory;
    }

    public List<OrderDto> findAll() {
        return repository.findAll().stream().map(this::toDto).toList();
    }

    public OrderDto findById(Long id) {
        return repository.findById(id)
                .map(this::toDto)
                .orElseThrow(() -> new OrderNotFoundException(id));
    }

    @Transactional
    public OrderDto create(CreateOrderRequest req) {
        Order order = new Order(req.customerId());

        // 1) Validate + reserve stock for every line item, in order
        for (CreateOrderItemRequest item : req.items()) {
            InventoryClient.InventoryItemDto stock = fetchStock(item.sku());
            if (stock.quantity() < item.quantity()) {
                throw new OrderRejectedException(
                        "Insufficient stock for " + item.sku() +
                                ": have " + stock.quantity() + ", need " + item.quantity());
            }
            inventory.updateQuantity(item.sku(), stock.quantity() - item.quantity());
            order.addItem(item.sku(), item.quantity());
        }

        // 2) Save order with items
        Order saved = repository.save(order);
        return toDto(saved);
    }

    private InventoryClient.InventoryItemDto fetchStock(String sku) {
        try {
            return inventory.getBySku(sku);
        } catch (HttpClientErrorException.NotFound e) {
            throw new OrderRejectedException("SKU not found in inventory: " + sku);
        }
    }

    private OrderDto toDto(Order o) {
        List<OrderItemDto> items = o.getItems().stream()
                .map(i -> new OrderItemDto(i.getSku(), i.getQuantity()))
                .toList();
        return new OrderDto(o.getId(), o.getCustomerId(), o.getStatus(), o.getCreatedAt(), items);
    }
}