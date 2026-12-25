package org.example.vehicleservicetracker.service;

import org.example.vehicleservicetracker.dto.*;
import org.example.vehicleservicetracker.entity.ServiceRecord;
import org.example.vehicleservicetracker.entity.Vehicle;
import org.example.vehicleservicetracker.exception.ResourceNotFoundException;
import org.example.vehicleservicetracker.repository.ServiceRecordRepository;
import org.example.vehicleservicetracker.repository.VehicleRepository;
import org.example.vehicleservicetracker.util.PageRequests;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class ServiceRecordService {

    @Autowired
    private SettingsService settingsService;

    @Autowired
    private ServiceRecordRepository serviceRecordRepository;

    @Autowired
    private VehicleRepository vehicleRepository;

    @Autowired
    private VehicleService vehicleService;

    private void validateDates(ServiceRecordDTO dto) {
        LocalDate today = LocalDate.now();
        if (dto.getServiceDate() != null && dto.getServiceDate().isAfter(today)) {
            throw new IllegalArgumentException("Service date cannot be in the future");
        }
        if (dto.getServiceDate() != null && dto.getNextServiceDate() != null
                && !dto.getNextServiceDate().isAfter(dto.getServiceDate())) {
            throw new IllegalArgumentException("Next service date must be after the service date");
        }
    }

    // Add Service Record
    public ServiceRecordDTO addServiceRecord(ServiceRecordDTO dto) {
        Vehicle vehicle = vehicleRepository.findById(dto.getVehicleId())
                .orElseThrow(() -> new ResourceNotFoundException("Vehicle not found with id: " + dto.getVehicleId()));

        ServiceRecord saved = serviceRecordRepository.save(mapToEntity(dto, vehicle));
        return mapToDTO(saved);
    }

    // Get All Service Records
    public List<ServiceRecordDTO> getAllServiceRecords() {
        return serviceRecordRepository.findAll()
                .stream().map(this::mapToDTO).collect(Collectors.toList());
    }

    // Get Service Records By Vehicle Id
    public List<ServiceRecordDTO> getServiceRecordsByVehicleId(Long vehicleId) {
        return serviceRecordRepository.findByVehicleId(vehicleId)
                .stream().map(this::mapToDTO).collect(Collectors.toList());
    }

    // Get Service Record By Id
    public ServiceRecordDTO getServiceRecordById(Long id) {
        ServiceRecord record = serviceRecordRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Service record not found with id: " + id));
        return mapToDTO(record);
    }

    // Update Service Record
    public ServiceRecordDTO updateServiceRecord(Long id, ServiceRecordDTO dto) {
        ServiceRecord record = serviceRecordRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Service record not found with id: " + id));

        Vehicle vehicle = vehicleRepository.findById(dto.getVehicleId())
                .orElseThrow(() -> new ResourceNotFoundException("Vehicle not found with id: " + dto.getVehicleId()));
        record.setVehicle(vehicle);

        record.setServiceDate(dto.getServiceDate());
        record.setServiceType(dto.getServiceType());
        record.setServiceCenter(settingsService.getShopName());
        record.setCost(dto.getCost());
        record.setOdometerReading(dto.getOdometerReading());
        record.setNextServiceDate(dto.getNextServiceDate());
        record.setRemarks(dto.getRemarks());

        return mapToDTO(serviceRecordRepository.save(record));
    }

    // Delete Service Record
    public void deleteServiceRecord(Long id) {
        ServiceRecord record = serviceRecordRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Service record not found with id: " + id));
        serviceRecordRepository.delete(record);
    }

    // Vehicle detail page: vehicle + full history (newest first) + totals
    public VehicleDetailDTO getVehicleDetails(Long vehicleId) {
        VehicleDTO vehicle = vehicleService.getVehicleById(vehicleId); // 404 if missing

        List<ServiceRecordDTO> services = serviceRecordRepository
                .findByVehicleIdOrderByServiceDateDescIdDesc(vehicleId)
                .stream().map(this::mapToDTO).toList();

        double totalSpent = services.stream()
                .mapToDouble(s -> s.getCost() == null ? 0.0 : s.getCost())
                .sum();

        return new VehicleDetailDTO(vehicle, services, services.size(), totalSpent);
    }

    // Dashboard
    public DashboardDTO getDashboard() {
        DashboardDTO dashboard = new DashboardDTO();
        LocalDate today = LocalDate.now();

        dashboard.setTotalVehicles(vehicleRepository.count());
        dashboard.setTotalServices(serviceRecordRepository.count());

        Double totalCost = serviceRecordRepository.getTotalServiceCost();
        dashboard.setTotalServiceCost(totalCost != null ? totalCost : 0.0);

        // Upcoming (next 30 days): only each vehicle's LATEST record counts,
        // so an old record's stale "next date" no longer shows up.
        LocalDate thirtyDaysLater = today.plusDays(30);
        dashboard.setUpcomingServices(
                serviceRecordRepository.latestByVehicleId().values().stream()
                        .filter(r -> r.getNextServiceDate() != null
                                && !r.getNextServiceDate().isBefore(today)
                                && !r.getNextServiceDate().isAfter(thirtyDaysLater))
                        .sorted(Comparator.comparing(ServiceRecord::getNextServiceDate))
                        .map(this::mapToDTO)
                        .toList());

        // Vehicles needing attention (overdue + due soon), most urgent first
        List<VehicleDTO> vehicles = vehicleService.getAllVehicles();
        dashboard.setOverdueVehicles(vehicles.stream()
                .filter(v -> v.getServiceStatus() == ServiceStatus.OVERDUE).count());
        dashboard.setDueSoonVehicles(vehicles.stream()
                .filter(v -> v.getServiceStatus() == ServiceStatus.DUE_SOON).count());
        dashboard.setAttentionVehicles(vehicles.stream()
                .filter(v -> v.getServiceStatus() == ServiceStatus.OVERDUE
                        || v.getServiceStatus() == ServiceStatus.DUE_SOON)
                .sorted(Comparator.comparing(VehicleDTO::getDaysUntilDue))
                .limit(10)
                .toList());

        // 5 most recent services
        dashboard.setRecentServices(
                serviceRecordRepository.findTop5ByOrderByServiceDateDescIdDesc()
                        .stream().map(this::mapToDTO).toList());

        // Revenue for the last 6 months (months with no services show 0)
        YearMonth current = YearMonth.now();
        Map<YearMonth, Double> totals = new HashMap<>();
        for (ServiceRecord r : serviceRecordRepository
                .findByServiceDateGreaterThanEqual(current.minusMonths(5).atDay(1))) {
            if (r.getServiceDate() == null) continue;
            totals.merge(YearMonth.from(r.getServiceDate()),
                    r.getCost() == null ? 0.0 : r.getCost(), Double::sum);
        }
        List<MonthlyRevenueDTO> monthly = new ArrayList<>();
        for (int i = 5; i >= 0; i--) {
            YearMonth ym = current.minusMonths(i);
            monthly.add(new MonthlyRevenueDTO(ym.toString(), totals.getOrDefault(ym, 0.0)));
        }
        dashboard.setMonthlyRevenue(monthly);

        // Service count per type
        dashboard.setServiceTypeBreakdown(
                serviceRecordRepository.countByServiceType().stream()
                        .map(row -> new ServiceTypeCountDTO((String) row[0], (Long) row[1]))
                        .toList());

        return dashboard;
    }

    // Mappers
    private ServiceRecord mapToEntity(ServiceRecordDTO dto, Vehicle vehicle) {
        ServiceRecord record = new ServiceRecord();
        record.setVehicle(vehicle);
        record.setServiceDate(dto.getServiceDate());
        record.setServiceType(dto.getServiceType());
        record.setServiceCenter(settingsService.getShopName());
        record.setCost(dto.getCost());
        record.setOdometerReading(dto.getOdometerReading());
        record.setNextServiceDate(dto.getNextServiceDate());
        record.setRemarks(dto.getRemarks());
        return record;
    }

    private ServiceRecordDTO mapToDTO(ServiceRecord record) {
        ServiceRecordDTO dto = new ServiceRecordDTO();
        dto.setId(record.getId());
        dto.setVehicleId(record.getVehicle().getId());
        dto.setVehicleNumber(record.getVehicle().getVehicleNumber());
        dto.setServiceDate(record.getServiceDate());
        dto.setServiceType(record.getServiceType());
        dto.setServiceCenter(record.getServiceCenter());
        dto.setCost(record.getCost());
        dto.setOdometerReading(record.getOdometerReading());
        dto.setNextServiceDate(record.getNextServiceDate());
        dto.setRemarks(record.getRemarks());
        return dto;
    }

    public PageResponse<ServiceRecordDTO> getPage(int page, int size, String sortBy, String direction) {
        PageRequest request = PageRequests.of(page, size, sortBy, direction,
                Set.of("id", "serviceDate", "nextServiceDate", "cost", "odometerReading"));
        Page<ServiceRecord> result = serviceRecordRepository.findAll(request);
        return new PageResponse<>(result.getContent().stream().map(this::mapToDTO).toList(),
                result.getNumber(), result.getSize(), result.getTotalElements(), result.getTotalPages());
    }
}