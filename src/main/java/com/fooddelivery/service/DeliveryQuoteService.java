package com.fooddelivery.service;

import com.fooddelivery.dao.DeliveryPricingDAO;
import com.fooddelivery.model.DeliveryPricing;
import com.fooddelivery.model.DeliveryQuote;
import com.fooddelivery.service.DeliveryRouteService.DeliveryRouteException;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DeliveryQuoteService {
    private static final Logger LOGGER = Logger.getLogger(DeliveryQuoteService.class.getName());
    private final DeliveryPricingDAO pricingDAO;
    private final DeliveryRouteService routeService;

    public DeliveryQuoteService() {
        this(new DeliveryPricingDAO(), new DeliveryRouteService());
    }

    DeliveryQuoteService(DeliveryPricingDAO pricingDAO, DeliveryRouteService routeService) {
        this.pricingDAO = pricingDAO;
        this.routeService = routeService;
    }

    public DeliveryQuote quote(String address) throws QuoteException {
        return quote(address, null, null);
    }

    public DeliveryQuote quote(String address, String latitudeValue, String longitudeValue) throws QuoteException {
        final DeliveryPricing pricing;
        try {
            pricing = pricingDAO.getCurrent();
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Unable to load delivery pricing", e);
            throw new QuoteException("Delivery pricing is unavailable. Please try again later.", e, true);
        }
        if (!pricing.isEnabled()) {
            throw new QuoteException("Delivery service is currently unavailable. Please contact the restaurant.");
        }

        final DeliveryRouteService.RouteResult route;
        try {
            if (isBlank(latitudeValue) && isBlank(longitudeValue)) {
                route = routeService.getDrivingRoute(address);
            } else {
                if (isBlank(latitudeValue) || isBlank(longitudeValue)) {
                    throw new QuoteException("Select a delivery location on the map or enter a complete address.");
                }
                double latitude = Double.parseDouble(latitudeValue.trim());
                double longitude = Double.parseDouble(longitudeValue.trim());
                route = routeService.getDrivingRoute(latitude, longitude);
            }
        } catch (NumberFormatException e) {
            throw new QuoteException("The selected map location is invalid. Please choose it again.");
        } catch (DeliveryRouteException e) {
            if (e.isServiceUnavailable()) {
                LOGGER.log(Level.WARNING, "Delivery route provider unavailable: {0}", e.getMessage());
            }
            throw new QuoteException(e.getMessage(), e, e.isServiceUnavailable());
        }

        BigDecimal maxDistanceMeters = pricing.getMaxDistanceKm().multiply(new BigDecimal("1000"));
        if (BigDecimal.valueOf(route.getDistanceMeters()).compareTo(maxDistanceMeters) > 0) {
            throw new QuoteException("This address is " + DeliveryFeeCalculator.distanceInKm(route.getDistanceMeters())
                    + " km away, beyond our " + pricing.getMaxDistanceKm().stripTrailingZeros().toPlainString()
                    + " km delivery limit.");
        }

        return new DeliveryQuote(route.getAddress(), route.getDistanceMeters(),
                DeliveryFeeCalculator.distanceInKm(route.getDistanceMeters()),
                DeliveryFeeCalculator.calculate(route.getDistanceMeters(), pricing), pricing,
                route.getLatitude(), route.getLongitude(), route.isAddressResolved());
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    public static class QuoteException extends Exception {
        private final boolean serviceUnavailable;

        public QuoteException(String message) {
            super(message);
            this.serviceUnavailable = false;
        }

        public QuoteException(String message, Throwable cause) {
            this(message, cause, false);
        }

        public QuoteException(String message, Throwable cause, boolean serviceUnavailable) {
            super(message, cause);
            this.serviceUnavailable = serviceUnavailable;
        }

        public boolean isServiceUnavailable() {
            return serviceUnavailable;
        }
    }
}
