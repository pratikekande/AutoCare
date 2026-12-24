package org.example.vehicleservicetracker.controller;

import org.example.vehicleservicetracker.service.InvoiceEmailService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class InvoiceController {

    private final InvoiceEmailService emailService;

    public InvoiceController(InvoiceEmailService emailService) {
        this.emailService = emailService;
    }

    @PostMapping("/api/services/{id}/invoice/email")
    public ResponseEntity<String> email(@PathVariable Long id) {
        return ResponseEntity.ok(emailService.send(id));
    }
}
