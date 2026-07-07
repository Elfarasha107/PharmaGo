package com.demo.IO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class PharmacyInventoryItemResponse {
    private Long medicineId;
    private int quantity;
}