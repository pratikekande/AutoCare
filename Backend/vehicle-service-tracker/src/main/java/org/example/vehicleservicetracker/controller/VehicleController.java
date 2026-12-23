package org.example.vehicleservicetracker.controller;

import jakarta.validation.Valid;
import org.example.vehicleservicetracker.dto.PageResponse;
import org.example.vehicleservicetracker.dto.VehicleDTO;
import org.example.vehicleservicetracker.dto.VehicleDetailDTO;
import org.example.vehicleservicetracker.service.ServiceRecordService;
import org.example.vehicleservicetracker.service.VehicleService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/vehicles")
public class VehicleController {

    @Autowired
    private VehicleService vehicleService;

    @Autowired
    private ServiceRecordService serviceRecordService;

    @PostMapping
    public ResponseEntity<VehicleDTO> addVehicle(@Valid @RequestBody VehicleDTO dto) {
        return ResponseEntity.ok(vehicleService.addVehicle(dto));
    }

    @GetMapping
    public ResponseEntity<List<VehicleDTO>> getAllVehicles() {
        return ResponseEntity.ok(vehicleService.getAllVehicles());
    }

    @GetMapping("/{id}")
    public ResponseEntity<VehicleDTO> getVehicleById(@PathVariable Long id) {
        return ResponseEntity.ok(vehicleService.getVehicleById(id));
    }

    @GetMapping("/{id}/details")
    public ResponseEntity<VehicleDetailDTO> getVehicleDetails(@PathVariable Long id) {
        return ResponseEntity.ok(serviceRecordService.getVehicleDetails(id));
    }

    @PutMapping("/{id}")
    public ResponseEntity<VehicleDTO> updateVehicle(@PathVariable Long id, @Valid @RequestBody VehicleDTO dto) {
        return ResponseEntity.ok(vehicleService.updateVehicle(id, dto));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<String> deleteVehicle(@PathVariable Long id) {
        vehicleService.deleteVehicle(id);
        return ResponseEntity.ok("Vehicle deleted successfully");
    }

    @GetMapping("/search/owner")
    public ResponseEntity<List<VehicleDTO>> searchByOwner(@RequestParam String ownerName) {
        return ResponseEntity.ok(vehicleService.searchByOwner(ownerName));
    }

    @GetMapping("/search/vehicle-number")
    public ResponseEntity<List<VehicleDTO>> searchByVehicleNumber(@RequestParam String vehicleNumber) {
        return ResponseEntity.ok(vehicleService.searchByVehicleNumber(vehicleNumber));
    }

    @GetMapping("/search/brand")
    public ResponseEntity<List<VehicleDTO>> searchByBrand(@RequestParam String brand) {
        return ResponseEntity.ok(vehicleService.searchByBrand(brand));
    }

    @GetMapping("/search")
    public ResponseEntity<List<VehicleDTO>> search(@RequestParam String q) {
        return ResponseEntity.ok(vehicleService.search(q));
    }

    @GetMapping("/page")
    public PageResponse<VehicleDTO> getPage(
            @RequestParam(defaultValue = "") String q,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id") String sortBy,
            @RequestParam(defaultValue = "desc") String direction) {
        return vehicleService.getPage(q, page, size, sortBy, direction);
    }
}