package org.example.vehicleservicetracker.dto;

import java.util.List;

public class DashboardDTO {

    private long totalVehicles;
    private long totalServices;
    private double totalServiceCost;
    private long overdueVehicles;
    private long dueSoonVehicles;
    private List<ServiceRecordDTO> upcomingServices;
    private List<VehicleDTO> attentionVehicles;
    private List<ServiceRecordDTO> recentServices;
    private List<MonthlyRevenueDTO> monthlyRevenue;
    private List<ServiceTypeCountDTO> serviceTypeBreakdown;

    public DashboardDTO() {}

    public long getTotalVehicles() { return totalVehicles; }
    public void setTotalVehicles(long totalVehicles) { this.totalVehicles = totalVehicles; }

    public long getTotalServices() { return totalServices; }
    public void setTotalServices(long totalServices) { this.totalServices = totalServices; }

    public double getTotalServiceCost() { return totalServiceCost; }
    public void setTotalServiceCost(double totalServiceCost) { this.totalServiceCost = totalServiceCost; }

    public long getOverdueVehicles() { return overdueVehicles; }
    public void setOverdueVehicles(long overdueVehicles) { this.overdueVehicles = overdueVehicles; }

    public long getDueSoonVehicles() { return dueSoonVehicles; }
    public void setDueSoonVehicles(long dueSoonVehicles) { this.dueSoonVehicles = dueSoonVehicles; }

    public List<ServiceRecordDTO> getUpcomingServices() { return upcomingServices; }
    public void setUpcomingServices(List<ServiceRecordDTO> upcomingServices) { this.upcomingServices = upcomingServices; }

    public List<VehicleDTO> getAttentionVehicles() { return attentionVehicles; }
    public void setAttentionVehicles(List<VehicleDTO> attentionVehicles) { this.attentionVehicles = attentionVehicles; }

    public List<ServiceRecordDTO> getRecentServices() { return recentServices; }
    public void setRecentServices(List<ServiceRecordDTO> recentServices) { this.recentServices = recentServices; }

    public List<MonthlyRevenueDTO> getMonthlyRevenue() { return monthlyRevenue; }
    public void setMonthlyRevenue(List<MonthlyRevenueDTO> monthlyRevenue) { this.monthlyRevenue = monthlyRevenue; }

    public List<ServiceTypeCountDTO> getServiceTypeBreakdown() { return serviceTypeBreakdown; }
    public void setServiceTypeBreakdown(List<ServiceTypeCountDTO> serviceTypeBreakdown) { this.serviceTypeBreakdown = serviceTypeBreakdown; }
}