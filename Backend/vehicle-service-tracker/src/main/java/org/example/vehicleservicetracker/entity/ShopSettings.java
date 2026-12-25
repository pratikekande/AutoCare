package org.example.vehicleservicetracker.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** A single row (id = 1) holding the service center's details. */
@Entity
@Table(name = "shop_settings")
public class ShopSettings {

    @Id
    private Long id = 1L;

    @Column(nullable = false)
    private String shopName;

    public String getShopName() { return shopName; }
    public void setShopName(String shopName) { this.shopName = shopName; }
}
