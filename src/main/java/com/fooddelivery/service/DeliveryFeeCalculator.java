package com.fooddelivery.service;

import com.fooddelivery.model.DeliveryPricing;

import java.math.BigDecimal;
import java.math.RoundingMode;

public final class DeliveryFeeCalculator {
    private static final BigDecimal METERS_PER_KILOMETER = new BigDecimal("1000");

    private DeliveryFeeCalculator() {
    }

    public static BigDecimal calculate(long distanceMeters, DeliveryPricing pricing) {
        if (distanceMeters < 0 || pricing == null) {
            throw new IllegalArgumentException("Distance and pricing are required");
        }

        BigDecimal distanceKm = BigDecimal.valueOf(distanceMeters)
                .divide(METERS_PER_KILOMETER, 6, RoundingMode.HALF_UP);
        BigDecimal calculated = pricing.getBaseFee()
                .add(distanceKm.multiply(pricing.getPerKmRate()));
        return calculated.max(pricing.getMinimumFee()).setScale(2, RoundingMode.HALF_UP);
    }

    public static BigDecimal distanceInKm(long distanceMeters) {
        return BigDecimal.valueOf(distanceMeters)
                .divide(METERS_PER_KILOMETER, 3, RoundingMode.HALF_UP);
    }
}
