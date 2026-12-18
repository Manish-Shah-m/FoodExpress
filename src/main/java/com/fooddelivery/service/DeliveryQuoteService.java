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

        final long distanceMeters;
        try {
            distanceMeters = routeService.getDrivingDistanceMeters(address);
        } catch (DeliveryRouteException e) {
            if (e.isServiceUnavailable()) {
                LOGGER.log(Level.WARNING, "Delivery route provider unavailable: {0}", e.getMessage());
            }
            throw new QuoteException(e.getMessage(), e, e.isServiceUnavailable());
        }

        BigDecimal maxDistanceMeters = pricing.getMaxDistanceKm().multiply(new BigDecimal("1000"));
        if (BigDecimal.valueOf(distanceMeters).compareTo(maxDistanceMeters) > 0) {
            throw new QuoteException("This address is " + DeliveryFeeCalculator.distanceInKm(distanceMeters)
                    + " km away, beyond our " + pricing.getMaxDistanceKm().stripTrailingZeros().toPlainString()
                    + " km delivery limit.");
        }

        return new DeliveryQuote(address.trim(), distanceMeters,
                DeliveryFeeCalculator.distanceInKm(distanceMeters),
                DeliveryFeeCalculator.calculate(distanceMeters, pricing), pricing);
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
