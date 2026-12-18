package com.fooddelivery.model;

import java.math.BigDecimal;

public class DeliveryPricing {
    private BigDecimal baseFee;
    private BigDecimal perKmRate;
    private BigDecimal minimumFee;
    private BigDecimal maxDistanceKm;
    private boolean enabled;

    public DeliveryPricing(BigDecimal baseFee, BigDecimal perKmRate, BigDecimal minimumFee,
                           BigDecimal maxDistanceKm, boolean enabled) {
        this.baseFee = baseFee;
        this.perKmRate = perKmRate;
        this.minimumFee = minimumFee;
        this.maxDistanceKm = maxDistanceKm;
        this.enabled = enabled;
    }

    public BigDecimal getBaseFee() { return baseFee; }
    public BigDecimal getPerKmRate() { return perKmRate; }
    public BigDecimal getMinimumFee() { return minimumFee; }
    public BigDecimal getMaxDistanceKm() { return maxDistanceKm; }
    public boolean isEnabled() { return enabled; }

    public boolean hasSameRates(DeliveryPricing other) {
        return other != null
                && baseFee.compareTo(other.baseFee) == 0
                && perKmRate.compareTo(other.perKmRate) == 0
                && minimumFee.compareTo(other.minimumFee) == 0
                && maxDistanceKm.compareTo(other.maxDistanceKm) == 0
                && enabled == other.enabled;
    }
}
