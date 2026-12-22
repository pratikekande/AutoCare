// VehicleDetailDTO.java  (used in Step 4)
package org.example.vehicleservicetracker.dto;

import java.util.List;

public record VehicleDetailDTO(
        VehicleDTO vehicle,
        List<ServiceRecordDTO> services,
        int serviceCount,
        double totalSpent
) {}