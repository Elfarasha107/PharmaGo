package com.demo.Controllers;


import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import com.demo.IO.AppResponse;
import com.demo.IO.MedicineRequest;
import com.demo.Serv_imp.MedicineServImp;
import com.demo.Serv_imp.ProductSeedService;



@RestController
@RequestMapping("/medicines")
public class MedicineController {

    @Autowired
    private MedicineServImp medicineService;

    @Autowired
    private ProductSeedService productSeedService;

    // ================= ADD MEDICINE =================
    @PostMapping("/add")
    public ResponseEntity<AppResponse> addMedicine(
    			@ModelAttribute ("request") MedicineRequest request,
            @RequestPart(value = "image", required = false) MultipartFile image
    ) throws IOException {
        AppResponse response = medicineService.addMedicine(request, image);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= UPDATE MEDICINE =================
    @PutMapping("/{id}")
    public ResponseEntity<AppResponse> updateMedicine(
            @PathVariable Long id,
            @RequestBody MedicineRequest request
    ) {
        AppResponse response = medicineService.updateMedicine(id, request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= DELETE MEDICINE =================
    @DeleteMapping("/{id}")
    public ResponseEntity<AppResponse> deleteMedicine(@PathVariable Long id) {
        AppResponse response = medicineService.deleteMedicine(id);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= GET ALL =================
    @GetMapping
    public ResponseEntity<AppResponse> getAllMedicines() {
        AppResponse response = new AppResponse();
        try {
            productSeedService.ensureProductsAvailable();
            response = medicineService.getAllMedicines();
            if (response.getMedicineList() == null || response.getMedicineList().isEmpty()) {
                productSeedService.reseedProducts();
                response = medicineService.getAllMedicines();
            }
            if (response.getMedicineList() == null || response.getMedicineList().isEmpty()) {
                response.setMedicineList(productSeedService.getSeedAsResponses());
            }
            response.setStatusCode(200);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.setStatusCode(200);
            try { response.setMedicineList(productSeedService.getSeedAsResponses()); }
            catch (Exception ignored) {}
            response.setSuccessMessage("Products loaded from seed fallback because DB seed failed: " + e.getMessage());
            return ResponseEntity.ok(response);
        }
    }


    // ================= RESEED PRODUCTS FROM CSV DATA =================
    @GetMapping("/reseed")
    public ResponseEntity<AppResponse> reseedMedicines() {
        AppResponse response = new AppResponse();
        try {
            int count = productSeedService.reseedProducts();
            response.setStatusCode(200);
            response.setSuccessMessage("Products synced successfully: " + count);
            response.setMedicineList(medicineService.getAllMedicines().getMedicineList());
            if (response.getMedicineList() == null || response.getMedicineList().isEmpty()) {
                response.setMedicineList(productSeedService.getSeedAsResponses());
            }
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.setStatusCode(200);
            response.setSuccessMessage("Products loaded from seed fallback: " + e.getMessage());
            try { response.setMedicineList(productSeedService.getSeedAsResponses()); }
            catch (Exception ignored) {}
            return ResponseEntity.ok(response);
        }
    }

    // ================= QUICK COUNT FOR TESTING =================
    @GetMapping("/count")
    public ResponseEntity<AppResponse> countMedicines() {
        AppResponse response = new AppResponse();
        try {
            productSeedService.ensureProductsAvailable();
            response.setStatusCode(200);
            response.setSuccessMessage("Products in database: " + medicineService.getAllMedicines().getMedicineList().size());
            response.setMedicineList(medicineService.getAllMedicines().getMedicineList());
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.setStatusCode(200);
            response.setSuccessMessage("Seed fallback count: 400");
            try { response.setMedicineList(productSeedService.getSeedAsResponses()); } catch (Exception ignored) {}
            return ResponseEntity.ok(response);
        }
    }

    // ================= GET BY ID =================
    @GetMapping("/{id}")
    public ResponseEntity<AppResponse> getMedicineById(@PathVariable Long id) {
        AppResponse response = medicineService.getMedicineById(id);
        return ResponseEntity.ok(response);
    }

    // ================= SEARCH BY NAME =================
    @GetMapping("/search")
    public ResponseEntity<AppResponse> searchByName(@RequestParam String name) {
        AppResponse response = medicineService.getMedicinesByName(name);
        return ResponseEntity.ok(response);
    }

    // ================= SEARCH BY CATEGORY =================
    @GetMapping("/category")
    public ResponseEntity<AppResponse> searchByCategory(@RequestParam String category) {
        AppResponse response = new AppResponse();
        try { productSeedService.ensureProductsAvailable(); } catch (Exception ignored) {}
        String wanted = productSeedService.normalizeCategory(category);
        AppResponse all = medicineService.getAllMedicines();
        response.setStatusCode(200);
        response.setMedicineList(all.getMedicineList().stream()
                .filter(m -> productSeedService.normalizeCategory(m.getCategory()).equals(wanted))
                .collect(Collectors.toList()));
        return ResponseEntity.ok(response);
    }

    // ================= MEDICINES IN PHARMACY =================
    @GetMapping("/pharmacy/{pharmacyId}")
    public ResponseEntity<AppResponse> getMedicinesInPharmacy(@PathVariable Long pharmacyId) {
        AppResponse response = medicineService.GetMedicinesInPharmacy(pharmacyId);
        return ResponseEntity.ok(response);
    }

    // ================= PRESCRIPTION REQUIRED =================
    @GetMapping("/prescription")
    public ResponseEntity<AppResponse> getRequiresPrescription() {
        AppResponse response = medicineService.getRequiresPrescription();
        return ResponseEntity.ok(response);
    }

    // ================= OTC =================
    @GetMapping("/otc")
    public ResponseEntity<AppResponse> getNotRequiresPrescription() {
        AppResponse response = medicineService.getNotRequiresPrescription();
        return ResponseEntity.ok(response);
    }

    // ================= CHANGE IMAGE =================
    @PutMapping("/{id}/image")
    public ResponseEntity<AppResponse> changeImage(
            @PathVariable Long id,
            @RequestParam MultipartFile image
    ) {
        AppResponse response = medicineService.changeMedicineImage(id, image);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }


    // ================= GET CATEGORIES =================
    @GetMapping("/categories")
    public ResponseEntity<List<String>> getCategories() {
        return ResponseEntity.ok(medicineService.getCategoriesList());
    }

    // ================= AUTOCOMPLETE =================
    @GetMapping("/autocomplete")
    public ResponseEntity<List<String>> autocomplete(@RequestParam String prefix) {
        return ResponseEntity.ok(medicineService.findTop7ByNameStartingWith(prefix));
    }
}
