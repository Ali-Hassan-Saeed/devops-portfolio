package com.mstest.order;

import org.slf4j.MDC;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.Map;

@Component
public class InventoryClient {

    private final RestClient restClient;

    public InventoryClient(@Value("${inventory.base-url}") String baseUrl) {
        this.restClient = RestClient.builder()
                .baseUrl(baseUrl)
                .requestInterceptor((request, body, execution) -> {
                    String cid = MDC.get("correlationId");
                    if (cid != null) {
                        request.getHeaders().add("X-Correlation-ID", cid);
                    }
                    return execution.execute(request, body);
                })
                .build();
    }

    public InventoryItemDto getBySku(String sku) {
        return restClient.get()
                .uri("/api/inventory/{sku}", sku)
                .retrieve()
                .body(InventoryItemDto.class);
    }

    public void updateQuantity(String sku, int quantity) {
        restClient.put()
                .uri("/api/inventory/{sku}/stock", sku)
                .contentType(MediaType.APPLICATION_JSON)
                .body(Map.of("quantity", quantity))
                .retrieve()
                .toBodilessEntity();
    }

    public record InventoryItemDto(Long id, String sku, Integer quantity) {}
}