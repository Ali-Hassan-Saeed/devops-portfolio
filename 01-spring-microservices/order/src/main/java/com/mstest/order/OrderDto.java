package com.mstest.order;

import java.time.Instant;
import java.util.List;

public record OrderDto(Long id, String customerId, String status, Instant createdAt,
                       List<OrderItemDto> items) {}