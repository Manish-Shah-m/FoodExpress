package com.fooddelivery.servlet;

import com.fooddelivery.model.DeliveryQuote;
import com.fooddelivery.service.DeliveryQuoteService;
import com.fooddelivery.service.DeliveryQuoteService.QuoteException;
import org.json.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import javax.servlet.http.HttpSession;

@WebServlet("/deliveryQuote")
public class DeliveryQuoteServlet extends HttpServlet {
    private static final int SC_UNPROCESSABLE_ENTITY = 422;
    private final DeliveryQuoteService quoteService = new DeliveryQuoteService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customer") == null) {
            writeError(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "Please sign in before calculating a delivery quote.");
            return;
        }

        try {
            DeliveryQuote quote = quoteService.quote(request.getParameter("address"),
                    request.getParameter("latitude"), request.getParameter("longitude"));
            session.setAttribute("deliveryQuote", quote);
            JSONObject result = new JSONObject();
            result.put("address", quote.getAddress());
            result.put("distanceKm", quote.getDistanceKm());
            result.put("deliveryFee", quote.getDeliveryFee());
            result.put("latitude", quote.getLatitude());
            result.put("longitude", quote.getLongitude());
            result.put("addressResolved", quote.isAddressResolved());
            result.put("status", "OK");
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write(result.toString());
        } catch (QuoteException e) {
            session.removeAttribute("deliveryQuote");
            writeError(response, e.isServiceUnavailable()
                    ? HttpServletResponse.SC_SERVICE_UNAVAILABLE : SC_UNPROCESSABLE_ENTITY, e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

    private void writeError(HttpServletResponse response, int status, String message) throws IOException {
        JSONObject result = new JSONObject();
        result.put("status", "ERROR");
        result.put("message", message);
        response.setStatus(status);
        response.getWriter().write(result.toString());
    }
}
