package com.fooddelivery.model;

import java.math.BigDecimal;

public class DeliveryQuote {
    private final String address;
    private final long distanceMeters;
    private final BigDecimal distanceKm;
    private final BigDecimal deliveryFee;
    private final DeliveryPricing pricing;

    public DeliveryQuote(String address, long distanceMeters, BigDecimal distanceKm,
                         BigDecimal deliveryFee, DeliveryPricing pricing) {
        this.address = address;
        this.distanceMeters = distanceMeters;
        this.distanceKm = distanceKm;
        this.deliveryFee = deliveryFee;
        this.pricing = pricing;
    }

    public String getAddress() { return address; }
    public long getDistanceMeters() { return distanceMeters; }
    public BigDecimal getDistanceKm() { return distanceKm; }
    public BigDecimal getDeliveryFee() { return deliveryFee; }
    public DeliveryPricing getPricing() { return pricing; }
}
