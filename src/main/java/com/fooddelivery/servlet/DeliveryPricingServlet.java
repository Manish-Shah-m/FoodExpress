package com.fooddelivery.servlet;

import com.fooddelivery.dao.DeliveryPricingDAO;
import com.fooddelivery.model.DeliveryPricing;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/deliveryPricing")
public class DeliveryPricingServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(DeliveryPricingServlet.class.getName());
    private final DeliveryPricingDAO pricingDAO = new DeliveryPricingDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            response.sendRedirect(request.getContextPath() + "/adminLogin.jsp");
            return;
        }

        try {
            BigDecimal baseFee = parseAmount(request.getParameter("baseFee"), "Base delivery fee", true);
            BigDecimal perKmRate = parseAmount(request.getParameter("perKmRate"), "Per-kilometer rate", true);
            BigDecimal minimumFee = parseAmount(request.getParameter("minimumFee"), "Minimum delivery fee", true);
            BigDecimal maxDistanceKm = parseAmount(request.getParameter("maxDistanceKm"), "Maximum delivery distance", false);

            if (maxDistanceKm.compareTo(BigDecimal.ZERO) <= 0) {
                throw new IllegalArgumentException("Maximum delivery distance must be greater than zero.");
            }
            if (baseFee.compareTo(new BigDecimal("100000")) > 0
                    || perKmRate.compareTo(new BigDecimal("100000")) > 0
                    || minimumFee.compareTo(new BigDecimal("100000")) > 0
                    || maxDistanceKm.compareTo(new BigDecimal("500")) > 0) {
                throw new IllegalArgumentException("One or more pricing values exceed the allowed limit.");
            }

            DeliveryPricing pricing = new DeliveryPricing(baseFee, perKmRate, minimumFee,
                    maxDistanceKm, "on".equals(request.getParameter("enabled")));
            pricingDAO.save(pricing);
            request.setAttribute("deliveryPricingSuccess", "Delivery pricing was updated.");
        } catch (IllegalArgumentException e) {
            request.setAttribute("deliveryPricingError", e.getMessage());
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Unable to update delivery pricing", e);
            request.setAttribute("deliveryPricingError", "Unable to save delivery pricing. Please try again.");
        }

        request.setAttribute("activeAdminTab", "deliveryPricing");
        request.getRequestDispatcher("/adminDashboard.jsp").forward(request, response);
    }

    private BigDecimal parseAmount(String value, String label, boolean allowZero) {
        if (value == null || value.trim().isEmpty()) {
            if (allowZero && "Base delivery fee".equals(label)) {
                return BigDecimal.ZERO.setScale(2);
            }
            throw new IllegalArgumentException(label + " is required.");
        }
        try {
            BigDecimal amount = new BigDecimal(value.trim());
            if (amount.scale() > 2 || amount.precision() > 10
                    || amount.compareTo(BigDecimal.ZERO) < 0
                    || (!allowZero && amount.compareTo(BigDecimal.ZERO) == 0)) {
                throw new IllegalArgumentException(label + " must be a non-negative number with up to 2 decimal places.");
            }
            return amount.setScale(2);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(label + " must be a valid number.");
        }
    }
}
