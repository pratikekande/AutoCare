package org.example.vehicleservicetracker.repository;

import org.example.vehicleservicetracker.entity.Vehicle;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface VehicleRepository extends JpaRepository<Vehicle, Long> {

    List<Vehicle> findByOwnerNameContainingIgnoreCase(String ownerName);
    List<Vehicle> findByVehicleNumberContainingIgnoreCase(String vehicleNumber);
    List<Vehicle> findByBrandContainingIgnoreCase(String brand);


    boolean existsByVehicleNumberIgnoreCase(String vehicleNumber);
    boolean existsByVehicleNumberIgnoreCaseAndIdNot(String vehicleNumber, Long id);

    @Query("SELECT v FROM Vehicle v WHERE LOWER(v.ownerName) LIKE LOWER(CONCAT('%', :q, '%')) " +
            "OR v.ownerPhone LIKE CONCAT('%', :q, '%') " +
            "OR LOWER(v.vehicleNumber) LIKE LOWER(CONCAT('%', :plate, '%'))")
    List<Vehicle> search(@Param("q") String q, @Param("plate") String plate);
}