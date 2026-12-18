package com.fooddelivery.service;

import com.fooddelivery.model.DeliveryPricing;
import org.junit.Test;

import java.math.BigDecimal;

import static org.junit.Assert.assertEquals;

public class DeliveryFeeCalculatorTest {
    private DeliveryPricing pricing(BigDecimal base, BigDecimal rate, BigDecimal minimum) {
        return new DeliveryPricing(base, rate, minimum, new BigDecimal("15.00"), true);
    }

    @Test
    public void calculatesBasePlusRoadDistanceRate() {
        BigDecimal fee = DeliveryFeeCalculator.calculate(5000,
                pricing(new BigDecimal("20"), new BigDecimal("15"), new BigDecimal("30")));

        assertEquals(new BigDecimal("95.00"), fee);
    }

    @Test
    public void appliesMinimumDeliveryFee() {
        BigDecimal fee = DeliveryFeeCalculator.calculate(1000,
                pricing(new BigDecimal("0"), new BigDecimal("5"), new BigDecimal("30")));

        assertEquals(new BigDecimal("30.00"), fee);
    }

    @Test
    public void roundsFinalFeeToTwoDecimalPlaces() {
        BigDecimal fee = DeliveryFeeCalculator.calculate(5555,
                pricing(new BigDecimal("20"), new BigDecimal("15"), new BigDecimal("0")));

        assertEquals(new BigDecimal("103.33"), fee);
    }
}
