package org.example.vehicleservicetracker.util;

import org.example.vehicleservicetracker.dto.ServiceStatus;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

public final class ServiceStatusCalculator {

    public static final int DUE_SOON_DAYS = 30;

    private ServiceStatusCalculator() {}

    /** Days from today until the due date. Negative = overdue. Null if no date. */
    public static Long daysUntil(LocalDate nextServiceDate, LocalDate today) {
        return nextServiceDate == null ? null : ChronoUnit.DAYS.between(today, nextServiceDate);
    }

    public static ServiceStatus statusFor(LocalDate nextServiceDate, LocalDate today) {
        Long days = daysUntil(nextServiceDate, today);
        if (days == null) return ServiceStatus.NO_DATA;
        if (days < 0) return ServiceStatus.OVERDUE;
        if (days <= DUE_SOON_DAYS) return ServiceStatus.DUE_SOON;
        return ServiceStatus.OK;
    }
}