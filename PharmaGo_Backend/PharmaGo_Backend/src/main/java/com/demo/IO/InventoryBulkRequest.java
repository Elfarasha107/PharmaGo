package com.demo.IO;

import java.util.List;
import lombok.Data;

@Data
public class InventoryBulkRequest {
    private List<InventoryBulkItemRequest> items;
}