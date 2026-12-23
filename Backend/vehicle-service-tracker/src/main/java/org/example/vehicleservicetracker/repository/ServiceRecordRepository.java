package org.example.vehicleservicetracker.repository;

import org.example.vehicleservicetracker.entity.ServiceRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Repository
public interface ServiceRecordRepository extends JpaRepository<ServiceRecord, Long> {

    List<ServiceRecord> findByVehicleId(Long vehicleId);

    List<ServiceRecord> findByVehicleIdOrderByServiceDateDescIdDesc(Long vehicleId);

    Optional<ServiceRecord> findFirstByVehicleIdOrderByServiceDateDescIdDesc(Long vehicleId);

    List<ServiceRecord> findByNextServiceDateBetween(LocalDate start, LocalDate end);

    List<ServiceRecord> findByServiceDateGreaterThanEqual(LocalDate from);

    List<ServiceRecord> findTop5ByOrderByServiceDateDescIdDesc();

    @Query("SELECT SUM(s.cost) FROM ServiceRecord s")
    Double getTotalServiceCost();

    /** Most recent service record of each vehicle (may return 2 rows if same-day ties). */
    @Query("SELECT s FROM ServiceRecord s WHERE s.serviceDate = " +
            "(SELECT MAX(s2.serviceDate) FROM ServiceRecord s2 WHERE s2.vehicle = s.vehicle)")
    List<ServiceRecord> findLatestForEachVehicle();

    /** vehicleId -> latest record, resolving same-day ties by highest id. */
    default Map<Long, ServiceRecord> latestByVehicleId() {
        return findLatestForEachVehicle().stream().collect(Collectors.toMap(
                r -> r.getVehicle().getId(),
                r -> r,
                (a, b) -> a.getId() > b.getId() ? a : b));
    }

    @Query("SELECT s.serviceType, COUNT(s) FROM ServiceRecord s " +
            "GROUP BY s.serviceType ORDER BY COUNT(s) DESC")
    List<Object[]> countByServiceType();


}