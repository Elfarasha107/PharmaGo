package com.demo.IO;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderDto {
	
	private Long id;
	private String status;
	private double totalPrice;
	private String paymentMethod;
	private String createdAt;
}
