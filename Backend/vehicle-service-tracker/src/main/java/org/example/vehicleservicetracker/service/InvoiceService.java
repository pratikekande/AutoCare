package org.example.vehicleservicetracker.service;

import com.lowagie.text.Document;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import org.example.vehicleservicetracker.entity.ServiceRecord;
import org.example.vehicleservicetracker.entity.Vehicle;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;

@Service
public class InvoiceService {

    private final String shopName;

    public InvoiceService(@Value("${app.shop.name:Service Center}") String shopName) {
        this.shopName = shopName;
    }

    public byte[] generate(ServiceRecord record) {
        Vehicle vehicle = record.getVehicle();

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        Document document = new Document(PageSize.A4);
        PdfWriter.getInstance(document, out);
        document.open();

        Font title = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18);
        document.add(new Paragraph(shopName, title));
        document.add(new Paragraph("Service Invoice  INV-" + String.format("%05d", record.getId())));
        document.add(new Paragraph(" "));

        PdfPTable table = new PdfPTable(2);
        table.setWidthPercentage(100);
        row(table, "Customer", vehicle.getOwnerName());
        row(table, "Phone", vehicle.getOwnerPhone());
        row(table, "Vehicle number", vehicle.getVehicleNumber());
        row(table, "Vehicle", text(vehicle.getBrand()) + " " + text(vehicle.getModel()));
        row(table, "Service date", record.getServiceDate());
        row(table, "Service type", record.getServiceType());
        row(table, "Service center", record.getServiceCenter());
        row(table, "Odometer (km)", record.getOdometerReading());
        row(table, "Remarks", record.getRemarks());
        row(table, "Next service due", record.getNextServiceDate());
        row(table, "Total amount",
                String.format("Rs. %.2f", record.getCost() == null ? 0.0 : record.getCost()));
        document.add(table);

        document.add(new Paragraph(" "));
        document.add(new Paragraph("Thank you for your visit."));
        document.close();
        return out.toByteArray();
    }

    private void row(PdfPTable table, String label, Object value) {
        table.addCell(label);
        String shown = text(value);
        table.addCell(shown.isBlank() ? "-" : shown);
    }

    private String text(Object value) {
        return value == null ? "" : value.toString();
    }
}
