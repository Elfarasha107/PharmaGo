package com.demo.IO;

import lombok.Data;

@Data
public class InventoryBulkItemRequest {
    private Long medicineId;
    private int quantity;
}