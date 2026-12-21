package com.fooddelivery.service;

import com.fooddelivery.dao.DeliveryPricingDAO;
import com.fooddelivery.model.DeliveryPricing;
import com.fooddelivery.model.DeliveryQuote;
import org.junit.Test;

import java.math.BigDecimal;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.fail;

public class DeliveryQuoteServiceTest {

    @Test
    public void coordinateQuoteUsesServerRouteAndCurrentPricing() throws Exception {
        DeliveryPricing pricing = pricing("15.00");
        DeliveryQuoteService service = service(pricing, 5197);

        DeliveryQuote quote = service.quote("untrusted browser label", "27.7000000", "85.3000000");

        assertEquals("Reverse geocoded address", quote.getAddress());
        assertEquals(new BigDecimal("5.197"), quote.getDistanceKm());
        assertEquals(new BigDecimal("97.96"), quote.getDeliveryFee());
        assertEquals(new BigDecimal("27.7000000"), quote.getLatitude());
        assertEquals(new BigDecimal("85.3000000"), quote.getLongitude());
    }

    @Test
    public void coordinateQuoteRejectsIncompleteCoordinatePair() throws Exception {
        try {
            service(pricing("15.00"), 5000).quote("Kathmandu, Nepal", "27.7000000", null);
            fail("Expected an incomplete coordinate pair to be rejected.");
        } catch (DeliveryQuoteService.QuoteException expected) {
            assertEquals("Select a delivery location on the map or enter a complete address.", expected.getMessage());
        }
    }

    @Test
    public void coordinateQuoteRejectsRoadDistanceOutsideConfiguredRadius() throws Exception {
        try {
            service(pricing("5.00"), 5200).quote("Kathmandu, Nepal", "27.7000000", "85.3000000");
            fail("Expected an out-of-radius route to be rejected.");
        } catch (DeliveryQuoteService.QuoteException expected) {
            assertEquals("This address is 5.200 km away, beyond our 5 km delivery limit.", expected.getMessage());
        }
    }

    private DeliveryQuoteService service(DeliveryPricing pricing, long distanceMeters) {
        DeliveryPricingDAO pricingDAO = new DeliveryPricingDAO() {
            @Override
            public DeliveryPricing getCurrent() {
                return pricing;
            }
        };
        DeliveryRouteService routeService = new DeliveryRouteService() {
            @Override
            public RouteResult getDrivingRoute(double latitude, double longitude) {
                return new RouteResult("Reverse geocoded address", latitude, longitude, distanceMeters, true);
            }
        };
        return new DeliveryQuoteService(pricingDAO, routeService);
    }

    private DeliveryPricing pricing(String maximumDistanceKm) {
        return new DeliveryPricing(new BigDecimal("20.00"), new BigDecimal("15.00"),
                new BigDecimal("30.00"), new BigDecimal(maximumDistanceKm), true);
    }
}
