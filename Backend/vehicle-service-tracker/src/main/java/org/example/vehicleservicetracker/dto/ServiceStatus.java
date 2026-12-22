package org.example.vehicleservicetracker.dto;

public enum ServiceStatus {
    OVERDUE,    // next service date has passed
    DUE_SOON,   // due within 30 days
    OK,         // due later than 30 days
    NO_DATA     // no service yet, or no next date set
}