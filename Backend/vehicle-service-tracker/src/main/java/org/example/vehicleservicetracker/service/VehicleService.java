package org.example.vehicleservicetracker.service;

import org.example.vehicleservicetracker.dto.PageResponse;
import org.example.vehicleservicetracker.dto.VehicleDTO;
import org.example.vehicleservicetracker.entity.ServiceRecord;
import org.example.vehicleservicetracker.entity.Vehicle;
import org.example.vehicleservicetracker.exception.ResourceNotFoundException;
import org.example.vehicleservicetracker.repository.ServiceRecordRepository;
import org.example.vehicleservicetracker.repository.VehicleRepository;
import org.example.vehicleservicetracker.util.PageRequests;
import org.example.vehicleservicetracker.util.ServiceStatusCalculator;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class VehicleService {

    @Autowired
    private VehicleRepository vehicleRepository;

    @Autowired
    private ServiceRecordRepository serviceRecordRepository;

    public VehicleDTO addVehicle(VehicleDTO dto) {
        String number = normalize(dto.getVehicleNumber());
        if (vehicleRepository.existsByVehicleNumberIgnoreCase(number)) {
            throw new IllegalArgumentException("Vehicle " + number + " already exists");
        }
        Vehicle vehicle = new Vehicle();
        apply(vehicle, dto, number);
        return mapToDTO(vehicleRepository.save(vehicle));
    }

    public List<VehicleDTO> getAllVehicles() {
        return toDTOs(vehicleRepository.findAll());
    }

    public VehicleDTO getVehicleById(Long id) {
        return mapToDTO(findVehicle(id));
    }

    public VehicleDTO updateVehicle(Long id, VehicleDTO dto) {
        Vehicle vehicle = findVehicle(id);
        String number = normalize(dto.getVehicleNumber());
        if (vehicleRepository.existsByVehicleNumberIgnoreCaseAndIdNot(number, id)) {
            throw new IllegalArgumentException("Vehicle " + number + " already exists");
        }
        apply(vehicle, dto, number);
        return mapToDTO(vehicleRepository.save(vehicle));
    }

    public void deleteVehicle(Long id) {
        vehicleRepository.delete(findVehicle(id));
    }

    public List<VehicleDTO> search(String q) {
        String term = q.trim();
        String plate = normalize(term);
        return toDTOs(vehicleRepository.search(term, plate.isEmpty() ? term : plate));
    }

    public PageResponse<VehicleDTO> getPage(String q, int page, int size, String sortBy, String direction) {
        PageRequest request = PageRequests.of(page, size, sortBy, direction,
                Set.of("id", "ownerName", "vehicleNumber", "brand", "purchaseYear"));
        String term = q.trim();
        String plate = normalize(term);
        Page<Vehicle> result = term.isEmpty()
                ? vehicleRepository.findAll(request)
                : vehicleRepository.searchPage(term, plate.isEmpty() ? term : plate, request);
        return new PageResponse<>(toDTOs(result.getContent()), result.getNumber(), result.getSize(),
                result.getTotalElements(), result.getTotalPages());
    }

    public List<VehicleDTO> searchByOwner(String ownerName) {
        return toDTOs(vehicleRepository.findByOwnerNameContainingIgnoreCase(ownerName));
    }

    public List<VehicleDTO> searchByVehicleNumber(String vehicleNumber) {
        return toDTOs(vehicleRepository.findByVehicleNumberContainingIgnoreCase(vehicleNumber));
    }

    public List<VehicleDTO> searchByBrand(String brand) {
        return toDTOs(vehicleRepository.findByBrandContainingIgnoreCase(brand));
    }

    private Vehicle findVehicle(Long id) {
        return vehicleRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Vehicle not found with id: " + id));
    }

    private String clean(String value) {
        return (value == null || value.isBlank()) ? null : value.trim();
    }

    private String normalize(String number) {
        return number.replaceAll("[\\s-]", "").toUpperCase();
    }

    private void apply(Vehicle vehicle, VehicleDTO dto, String number) {
        vehicle.setOwnerName(dto.getOwnerName().trim());
        vehicle.setOwnerPhone(clean(dto.getOwnerPhone()));
        vehicle.setOwnerEmail(clean(dto.getOwnerEmail()));
        vehicle.setVehicleNumber(number);
        vehicle.setBrand(dto.getBrand());
        vehicle.setModel(dto.getModel());
        vehicle.setFuelType(dto.getFuelType());
        vehicle.setPurchaseYear(dto.getPurchaseYear());
    }

    private List<VehicleDTO> toDTOs(List<Vehicle> vehicles) {
        Map<Long, ServiceRecord> latest = serviceRecordRepository.latestByVehicleId();
        return vehicles.stream()
                .map(v -> mapToDTO(v, latest.get(v.getId())))
                .collect(Collectors.toList());
    }

    private VehicleDTO mapToDTO(Vehicle vehicle) {
        ServiceRecord latest = serviceRecordRepository
                .findFirstByVehicleIdOrderByServiceDateDescIdDesc(vehicle.getId())
                .orElse(null);
        return mapToDTO(vehicle, latest);
    }

    private VehicleDTO mapToDTO(Vehicle vehicle, ServiceRecord latest) {
        VehicleDTO dto = new VehicleDTO();
        dto.setId(vehicle.getId());
        dto.setOwnerName(vehicle.getOwnerName());
        dto.setOwnerPhone(vehicle.getOwnerPhone());
        dto.setOwnerEmail(vehicle.getOwnerEmail());
        dto.setVehicleNumber(vehicle.getVehicleNumber());
        dto.setBrand(vehicle.getBrand());
        dto.setModel(vehicle.getModel());
        dto.setFuelType(vehicle.getFuelType());
        dto.setPurchaseYear(vehicle.getPurchaseYear());

        LocalDate today = LocalDate.now();
        if (latest != null) {
            dto.setLastServiceDate(latest.getServiceDate());
            dto.setNextServiceDate(latest.getNextServiceDate());
        }
        dto.setDaysUntilDue(ServiceStatusCalculator.daysUntil(dto.getNextServiceDate(), today));
        dto.setServiceStatus(ServiceStatusCalculator.statusFor(dto.getNextServiceDate(), today));
        return dto;
    }
}