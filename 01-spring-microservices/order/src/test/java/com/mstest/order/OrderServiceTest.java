package com.mstest.order;

import com.mstest.order.exception.OrderRejectedException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock
    private OrderRepository repository;

    @Mock
    private InventoryClient inventory;

    @InjectMocks
    private OrderService service;

    @Test
    void create_decrementsStock_andSaves() {
        when(inventory.getBySku("SKU-1"))
                .thenReturn(new InventoryClient.InventoryItemDto(1L, "SKU-1", 10));
        when(repository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        CreateOrderRequest req = new CreateOrderRequest("cust-1",
                List.of(new CreateOrderItemRequest("SKU-1", 3)));

        OrderDto dto = service.create(req);

        assertEquals("cust-1", dto.customerId());
        assertEquals(1, dto.items().size());
        verify(inventory).updateQuantity(eq("SKU-1"), eq(7));
    }

    @Test
    void create_throws_whenInsufficientStock() {
        when(inventory.getBySku("SKU-1"))
                .thenReturn(new InventoryClient.InventoryItemDto(1L, "SKU-1", 2));

        CreateOrderRequest req = new CreateOrderRequest("cust-1",
                List.of(new CreateOrderItemRequest("SKU-1", 5)));

        assertThrows(OrderRejectedException.class, () -> service.create(req));
        verify(inventory, never()).updateQuantity(anyString(), anyInt());
    }
}