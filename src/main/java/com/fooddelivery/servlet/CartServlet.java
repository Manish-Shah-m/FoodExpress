package com.fooddelivery.servlet;

import com.fooddelivery.dao.CartDAO;
import com.fooddelivery.model.Cart;
import org.json.JSONObject;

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
            } else if ("update".equals(action)) {
                handleUpdateCart(request, response);
            } else if ("remove".equals(action)) {
                handleRemoveFromCart(request, response);
            } else if ("clear".equals(action)) {
                handleClearCart(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/cart.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            if (isAjax(request)) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                writeJson(response, false, "Unable to update your cart.");
                return;
            }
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
            String sessionId = getCartKey(session);

            Cart cart = new Cart(sessionId, itemId, quantity);
            boolean success = cartDAO.addToCart(cart);

            if (isAjax(request)) {
                response.setStatus(success ? HttpServletResponse.SC_OK : HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                writeJson(response, success, success ? "Added to cart." : "Could not add that item.",
                        cartDAO.getCartItemCount(sessionId));
                return;
            }

            // Use PRG pattern - always redirect after POST
            if (success) {
                response.sendRedirect(request.getContextPath() + "/?success=added");
            } else {
                response.sendRedirect(request.getContextPath() + "/?error=failed");
            }

        } catch (NumberFormatException e) {
            if (isAjax(request)) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                writeJson(response, false, "Choose a valid item and quantity.");
                return;
            }
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/?error=invalid");
        }
    }

    private void handleUpdateCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int cartId = Integer.parseInt(request.getParameter("cartId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            if (quantity < 1 || quantity > 10) {
                response.sendRedirect(request.getContextPath() + "/cart.jsp?error=quantity");
                return;
            }
            boolean updated = cartDAO.setCartQuantity(
                    getCartKey(request.getSession(true)), cartId, quantity);
            response.sendRedirect(request.getContextPath() +
                    (updated ? "/cart.jsp?updated=true" : "/cart.jsp?error=update"));
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/cart.jsp?error=quantity");
        }
    }

    private void handleRemoveFromCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int cartId = Integer.parseInt(request.getParameter("cartId"));
            cartDAO.removeFromCart(cartId, getCartKey(request.getSession(true)));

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
        String sessionId = getCartKey(session);
        cartDAO.clearCart(sessionId);

        response.sendRedirect(request.getContextPath() + "/cart.jsp?cleared=true");
    }

    private String getCartKey(HttpSession session) {
        Object key = session.getAttribute("cartKey");
        return key instanceof String ? (String) key : session.getId();
    }

    private boolean isAjax(HttpServletRequest request) {
        return "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"));
    }

    private void writeJson(HttpServletResponse response, boolean success, String message)
            throws IOException {
        writeJson(response, success, message, null);
    }

    private void writeJson(HttpServletResponse response, boolean success, String message, Integer count)
            throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        JSONObject json = new JSONObject();
        json.put("success", success);
        json.put("message", message);
        if (count != null) json.put("count", count);
        response.getWriter().write(json.toString());
    }
}