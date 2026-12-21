package com.fooddelivery.servlet;

import com.fooddelivery.dao.CartDAO;
import com.fooddelivery.dao.OrderDAO;
import com.fooddelivery.model.Cart;
import com.fooddelivery.model.DeliveryQuote;
import com.fooddelivery.model.Order;
import com.fooddelivery.model.OrderDetail;
import com.fooddelivery.service.DeliveryQuoteService;
import com.fooddelivery.service.DeliveryQuoteService.QuoteException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger LOGGER = Logger.getLogger(CheckoutServlet.class.getName());
    private CartDAO cartDAO;
    private OrderDAO orderDAO;
    private DeliveryQuoteService quoteService;

    @Override
    public void init() throws ServletException {
        cartDAO = new CartDAO();
        orderDAO = new OrderDAO();
        quoteService = new DeliveryQuoteService();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Prevent caching
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        try {
            String customerName = request.getParameter("customerName");
            String address = request.getParameter("address");
            String latitude = request.getParameter("latitude");
            String longitude = request.getParameter("longitude");
            String phone = request.getParameter("phone");
            String paymentMethod = request.getParameter("paymentMethod");

            if (isNullOrEmpty(customerName) || isNullOrEmpty(address)
                    || isNullOrEmpty(phone) || isNullOrEmpty(paymentMethod)) {
                forwardWithError(request, response, "All fields are required.",
                        customerName, address, phone, paymentMethod, null, null);
                return;
            }
            if (customerName.trim().length() > 100 || address.trim().length() > 255
                    || !phone.matches("[0-9]{10}")
                    || !Arrays.asList("Cash on Delivery", "eSewa", "Bank Transfer").contains(paymentMethod)) {
                forwardWithError(request, response, "Check the name, 10-digit phone number, address, and payment method.",
                        customerName, address, phone, paymentMethod, null, null);
                return;
            }

            HttpSession session = request.getSession(true);
            String sessionId = getCartKey(session);

            List<Cart> cartItems = cartDAO.getCartItems(sessionId);

            if (cartItems.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/cart.jsp");
                return;
            }

            BigDecimal totalPrice = BigDecimal.ZERO;
            for (Cart item : cartItems) {
                if (item.getSubtotal() != null) {
                    totalPrice = totalPrice.add(item.getSubtotal());
                }
            }

            DeliveryQuote previousQuote = (DeliveryQuote) session.getAttribute("deliveryQuote");
            DeliveryQuote currentQuote;
            try {
                currentQuote = quoteService.quote(address, latitude, longitude);
            } catch (QuoteException e) {
                session.removeAttribute("deliveryQuote");
                forwardWithError(request, response, e.getMessage(),
                        customerName, address, phone, paymentMethod, totalPrice, null);
                return;
            }

            if (!matches(previousQuote, currentQuote)) {
                session.setAttribute("deliveryQuote", currentQuote);
                forwardWithError(request, response,
                        "Delivery pricing or route information has changed. Review the updated charge before placing your order.",
                        customerName, address, phone, paymentMethod, totalPrice, currentQuote);
                return;
            }

            BigDecimal orderTotal = totalPrice.add(currentQuote.getDeliveryFee())
                    .setScale(2, java.math.RoundingMode.HALF_UP);
            Order order = new Order(customerName.trim(), currentQuote.getAddress(), phone, orderTotal, paymentMethod);
            order.setDeliveryFee(currentQuote.getDeliveryFee());
            order.setDeliveryDistanceKm(currentQuote.getDistanceKm());
            order.setDeliveryLatitude(currentQuote.getLatitude());
            order.setDeliveryLongitude(currentQuote.getLongitude());

            // Create order details
            List<OrderDetail> orderDetails = new ArrayList<>();
            for (Cart item : cartItems) {
                OrderDetail detail = new OrderDetail(0, item.getItemId(), item.getQuantity(), item.getItemPrice());
                orderDetails.add(detail);
            }

            // Save order
            Integer customerId = (Integer) session.getAttribute("customerId");
            int orderId = orderDAO.createOrderWithDelivery(order, orderDetails, customerId,
                    currentQuote.getPricing());

            if (orderId > 0) {
                // Clear cart
                cartDAO.clearCart(sessionId);
                session.removeAttribute("deliveryQuote");

                // Store order ID in session
                session.setAttribute("lastOrderId", orderId);

                // Redirect to confirmation page
                response.sendRedirect(request.getContextPath() + "/orderConfirmation.jsp");
            } else if (orderId == -2) {
                DeliveryQuote updatedQuote = quoteService.quote(address, latitude, longitude);
                session.setAttribute("deliveryQuote", updatedQuote);
                forwardWithError(request, response,
                        "Delivery pricing changed while your order was being confirmed. Review the updated charge and submit again.",
                        customerName, address, phone, paymentMethod, totalPrice, updatedQuote);
            } else {
                forwardWithError(request, response, "Failed to place order. Please try again.",
                        customerName, address, phone, paymentMethod, totalPrice, currentQuote);
            }

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected checkout error", e);
            request.setAttribute("error", "An error occurred while placing your order. Please try again.");
            request.getRequestDispatcher("/checkout.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/checkout.jsp");
    }

    private boolean isNullOrEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }

    private boolean matches(DeliveryQuote previous, DeliveryQuote current) {
        return previous != null
                && previous.getLatitude().compareTo(current.getLatitude()) == 0
                && previous.getLongitude().compareTo(current.getLongitude()) == 0
                && previous.getDistanceMeters() == current.getDistanceMeters()
                && previous.getDeliveryFee().compareTo(current.getDeliveryFee()) == 0
                && previous.getPricing().hasSameRates(current.getPricing());
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response, String error,
                                  String customerName, String address, String phone, String paymentMethod,
                                  BigDecimal subtotal, DeliveryQuote quote)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("formCustomerName", customerName);
        request.setAttribute("formAddress", address);
        request.setAttribute("formPhone", phone);
        request.setAttribute("formPaymentMethod", paymentMethod);
        request.setAttribute("deliveryQuote", quote);
        if (subtotal != null) {
            request.setAttribute("checkoutSubtotal", subtotal);
        }
        request.getRequestDispatcher("/checkout.jsp").forward(request, response);
    }

    private String getCartKey(HttpSession session) {
        Object key = session.getAttribute("cartKey");
        return key instanceof String ? (String) key : session.getId();
    }
}