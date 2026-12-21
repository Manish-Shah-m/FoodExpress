package com.fooddelivery.model;

import java.math.BigDecimal;
import java.math.RoundingMode;

public class DeliveryQuote {
    private final String address;
    private final long distanceMeters;
    private final BigDecimal distanceKm;
    private final BigDecimal deliveryFee;
    private final DeliveryPricing pricing;
    private final BigDecimal latitude;
    private final BigDecimal longitude;
    private final boolean addressResolved;

    public DeliveryQuote(String address, long distanceMeters, BigDecimal distanceKm,
                         BigDecimal deliveryFee, DeliveryPricing pricing, double latitude,
                         double longitude, boolean addressResolved) {
        this.address = address;
        this.distanceMeters = distanceMeters;
        this.distanceKm = distanceKm;
        this.deliveryFee = deliveryFee;
        this.pricing = pricing;
        this.latitude = BigDecimal.valueOf(latitude).setScale(7, RoundingMode.HALF_UP);
        this.longitude = BigDecimal.valueOf(longitude).setScale(7, RoundingMode.HALF_UP);
        this.addressResolved = addressResolved;
    }

    public String getAddress() { return address; }
    public long getDistanceMeters() { return distanceMeters; }
    public BigDecimal getDistanceKm() { return distanceKm; }
    public BigDecimal getDeliveryFee() { return deliveryFee; }
    public DeliveryPricing getPricing() { return pricing; }
    public BigDecimal getLatitude() { return latitude; }
    public BigDecimal getLongitude() { return longitude; }
    public boolean isAddressResolved() { return addressResolved; }
}
