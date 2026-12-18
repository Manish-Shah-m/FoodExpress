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

        try {
            DeliveryQuote quote = quoteService.quote(request.getParameter("address"));
            request.getSession(true).setAttribute("deliveryQuote", quote);
            JSONObject result = new JSONObject();
            result.put("distanceKm", quote.getDistanceKm());
            result.put("deliveryFee", quote.getDeliveryFee());
            result.put("status", "OK");
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write(result.toString());
        } catch (QuoteException e) {
            request.getSession(true).removeAttribute("deliveryQuote");
            JSONObject result = new JSONObject();
            result.put("status", "ERROR");
            result.put("message", e.getMessage());
            response.setStatus(e.isServiceUnavailable()
                    ? HttpServletResponse.SC_SERVICE_UNAVAILABLE : SC_UNPROCESSABLE_ENTITY);
            response.getWriter().write(result.toString());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
