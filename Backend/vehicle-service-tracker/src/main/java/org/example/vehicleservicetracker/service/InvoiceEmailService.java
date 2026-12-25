package org.example.vehicleservicetracker.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import org.example.vehicleservicetracker.entity.ServiceRecord;
import org.example.vehicleservicetracker.entity.Vehicle;
import org.example.vehicleservicetracker.exception.ResourceNotFoundException;
import org.example.vehicleservicetracker.repository.ServiceRecordRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Service
public class InvoiceEmailService {

    private static final Logger log = LoggerFactory.getLogger(InvoiceEmailService.class);

    private final ServiceRecordRepository repository;
    private final InvoiceService invoiceService;
    private final JavaMailSender mailSender;
    private final String from;
    private final SettingsService settingsService;

    public InvoiceEmailService(ServiceRecordRepository repository,
                               InvoiceService invoiceService,
                               JavaMailSender mailSender,
                               @Value("${spring.mail.username:}") String from,
                               SettingsService settingsService) {
        this.repository = repository;
        this.invoiceService = invoiceService;
        this.mailSender = mailSender;
        this.from = from;
        this.settingsService = settingsService;
    }

    public String send(Long serviceId) {
        ServiceRecord record = repository.findById(serviceId)
                .orElseThrow(() -> new ResourceNotFoundException("Service record not found with id: " + serviceId));
        Vehicle vehicle = record.getVehicle();
        String to = vehicle.getOwnerEmail();

        if (to == null || to.isBlank()) {
            throw new IllegalArgumentException("Add the customer's email to this vehicle first");
        }
        if (from.isBlank()) {
            throw new IllegalArgumentException("Email is not set up. Set MAIL_USERNAME and MAIL_APP_PASSWORD.");
        }

        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true);
            helper.setFrom(from);
            helper.setTo(to);
            helper.setSubject("Service invoice - " + vehicle.getVehicleNumber());
            helper.setText("Dear " + vehicle.getOwnerName()
                    + ",\n\nYour service invoice is attached.\n\nThank you,\n" + settingsService.getShopName());
            helper.addAttachment("invoice-" + serviceId + ".pdf",
                    new ByteArrayResource(invoiceService.generate(record)));
            mailSender.send(message);
        } catch (MessagingException | MailException e) {
            log.error("Invoice email failed", e);
            throw new IllegalArgumentException("Could not send the email. Check the mail settings.");
        }
        return "Invoice sent to " + to;
    }
}
