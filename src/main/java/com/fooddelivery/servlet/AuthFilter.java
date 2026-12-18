package com.fooddelivery.servlet;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter(urlPatterns = {"/checkout.jsp", "/checkout", "/profile.jsp", "/orders.jsp"})
public class AuthFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("customer") == null) {
            String target = req.getServletPath();
            resp.sendRedirect(req.getContextPath() + "/login.jsp?redirect=" +
                    java.net.URLEncoder.encode(target, "UTF-8"));
            return;
        }
        chain.doFilter(request, response);
    }
}
