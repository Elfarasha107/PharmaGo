package com.demo.Serv_imp;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import com.demo.Entities.Medicine;
import com.demo.IO.MedicineResponse;
import com.demo.Repositories.MedicineRepository;

import jakarta.transaction.Transactional;
import lombok.Data;

@Service
public class ProductSeedService {

    @Autowired
    private MedicineRepository medicineRepository;

    @EventListener(ApplicationReadyEvent.class)
    public void seedOnStartup() {
        try {
            ensureProductsAvailable();
        } catch (Exception e) {
            System.out.println("Product seed failed: " + e.getMessage());
        }
    }

    @Transactional
    public int ensureProductsAvailable() throws Exception {
        long count = medicineRepository.count();
        int seedCount = readSeedItems().size();
        if (count < seedCount) {
            return reseedProducts();
        }
        return (int) count;
    }

    @Transactional
    public int reseedProducts() throws Exception {
        List<ProductSeedItem> items = readSeedItems();
        int count = 0;
        for (ProductSeedItem item : items) {
            if (item.getName() == null || item.getName().trim().isEmpty()) continue;
            Medicine medicine = medicineRepository.findFirstByNameIgnoreCase(item.getName().trim()).orElseGet(Medicine::new);
            medicine.setName(item.getName().trim());
            medicine.setDescription(item.getDescription() == null ? "" : item.getDescription().trim());
            medicine.setCategory(normalizeCategory(item.getCategory()));
            medicine.setImageUrl(item.getImageUrl() == null ? "" : item.getImageUrl().trim());
            medicine.setImagePublicId(item.getImagePublicId() == null ? "" : item.getImagePublicId().trim());
            medicine.setRequiresPrescription(item.isRequiresPrescription());
            medicine.setPrice(item.getPrice());
            medicineRepository.save(medicine);
            count++;
        }
        return count;
    }

    public List<ProductSeedItem> readSeedItems() throws Exception {
        ClassPathResource resource = new ClassPathResource("products-seed.json");
        try (InputStream inputStream = resource.getInputStream();
             BufferedReader reader = new BufferedReader(new InputStreamReader(inputStream, StandardCharsets.UTF_8))) {
            StringBuilder json = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                json.append(line).append('\n');
            }
            return parseSeedJson(json.toString());
        }
    }

    private List<ProductSeedItem> parseSeedJson(String json) {
        List<ProductSeedItem> items = new ArrayList<>();
        Matcher objectMatcher = Pattern.compile("\\{(.*?)\\}", Pattern.DOTALL).matcher(json);
        while (objectMatcher.find()) {
            String obj = objectMatcher.group(1);
            ProductSeedItem item = new ProductSeedItem();
            item.setName(extractString(obj, "name"));
            item.setDescription(extractString(obj, "description"));
            item.setCategory(extractString(obj, "category"));
            item.setImageUrl(extractString(obj, "imageUrl"));
            item.setImagePublicId(extractString(obj, "imagePublicId"));
            item.setBrand(extractString(obj, "brand"));
            item.setRequiresPrescription(extractBoolean(obj, "requiresPrescription"));
            item.setPrice(extractDouble(obj, "price"));
            if (item.getName() != null && !item.getName().trim().isEmpty()) {
                items.add(item);
            }
        }
        return items;
    }

    private String extractString(String obj, String field) {
        Pattern pattern = Pattern.compile("\\\"" + Pattern.quote(field) + "\\\"\\s*:\\s*\\\"((?:\\\\.|[^\\\"\\\\])*)\\\"", Pattern.DOTALL);
        Matcher matcher = pattern.matcher(obj);
        if (!matcher.find()) return "";
        return unescapeJson(matcher.group(1));
    }

    private boolean extractBoolean(String obj, String field) {
        Pattern pattern = Pattern.compile("\\\"" + Pattern.quote(field) + "\\\"\\s*:\\s*(true|false)", Pattern.CASE_INSENSITIVE);
        Matcher matcher = pattern.matcher(obj);
        return matcher.find() && Boolean.parseBoolean(matcher.group(1));
    }

    private double extractDouble(String obj, String field) {
        Pattern pattern = Pattern.compile("\\\"" + Pattern.quote(field) + "\\\"\\s*:\\s*(-?\\d+(?:\\.\\d+)?)");
        Matcher matcher = pattern.matcher(obj);
        if (!matcher.find()) return 0.0;
        try {
            return Double.parseDouble(matcher.group(1));
        } catch (NumberFormatException e) {
            return 0.0;
        }
    }

    private String unescapeJson(String value) {
        if (value == null) return "";
        return value
                .replace("\\\\", "\\")
                .replace("\\\"", "\"")
                .replace("\\/", "/")
                .replace("\\b", "\b")
                .replace("\\f", "\f")
                .replace("\\n", "\n")
                .replace("\\r", "\r")
                .replace("\\t", "\t");
    }

    public List<MedicineResponse> getSeedAsResponses() throws Exception {
        List<MedicineResponse> responses = new ArrayList<>();
        long id = 1L;
        for (ProductSeedItem item : readSeedItems()) {
            MedicineResponse response = MedicineResponse.builder()
                    .id(id++)
                    .name(item.getName())
                    .description(item.getDescription())
                    .category(normalizeCategory(item.getCategory()))
                    .imageUrl(item.getImageUrl())
                    .price(item.getPrice())
                    .requiresPrescription(item.isRequiresPrescription())
                    .build();
            responses.add(response);
        }
        return responses;
    }

    public String normalizeCategory(String category) {
        if (category == null) return "الأدوية";
        String c = category.trim().replaceAll("\\s+", " ");
        if (c.equals("أدوية")) return "الأدوية";
        if (c.equals("المكياج والاكسسوارات") || c.equals("المكياج و الاكسسوارات") || c.equals("المكياج والإكسسوارات")) return "المكياج و الاكسسوارات";
        return c;
    }

    @Data
    public static class ProductSeedItem {
        private String name;
        private String description;
        private String category;
        private String imageUrl;
        private String imagePublicId;
        private boolean requiresPrescription;
        private double price;
        private String brand;
    }
}
