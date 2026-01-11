package com.fooddelivery.servlet;

import com.fooddelivery.dao.CartDAO;
import com.fooddelivery.model.Cart;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private CartDAO cartDAO;

    @Override
    public void init() throws ServletException {
        cartDAO = new CartDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Prevent caching and resubmission
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate, post-check=0, pre-check=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        String action = request.getParameter("action");

        try {
            if ("add".equals(action)) {
                handleAddToCart(request, response);
            } else if ("remove".equals(action)) {
                handleRemoveFromCart(request, response);
            } else if ("clear".equals(action)) {
                handleClearCart(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/cart.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/cart.jsp?error=true");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("remove".equals(action)) {
            handleRemoveFromCart(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/cart.jsp");
        }
    }

    private void handleAddToCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int itemId = Integer.parseInt(request.getParameter("itemId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));

            if (quantity <= 0) quantity = 1;
            if (quantity > 10) quantity = 10;

            HttpSession session = request.getSession(true);
            String sessionId = session.getId();

            Cart cart = new Cart(sessionId, itemId, quantity);
            boolean success = cartDAO.addToCart(cart);

            // Use PRG pattern - always redirect after POST
            if (success) {
                response.sendRedirect(request.getContextPath() + "/?success=added");
            } else {
                response.sendRedirect(request.getContextPath() + "/?error=failed");
            }

        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/?error=invalid");
        }
    }

    private void handleRemoveFromCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int cartId = Integer.parseInt(request.getParameter("cartId"));
            cartDAO.removeFromCart(cartId);

            // Always redirect to prevent resubmission
            response.sendRedirect(request.getContextPath() + "/cart.jsp?removed=true");
        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/cart.jsp?error=true");
        }
    }

    private void handleClearCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(true);
        String sessionId = session.getId();
        cartDAO.clearCart(sessionId);

        response.sendRedirect(request.getContextPath() + "/cart.jsp?cleared=true");
    }
}