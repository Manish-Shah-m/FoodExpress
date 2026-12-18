package com.fooddelivery.servlet;

import org.junit.Test;

import static org.junit.Assert.assertEquals;

public class AuthServletRedirectTest {
    @Test
    public void prefixesContextPathForContextRelativeTarget() {
        assertEquals("/JAVAfinal/checkout.jsp",
                AuthServlet.getLoginRedirect("/JAVAfinal", "/checkout.jsp"));
    }

    @Test
    public void removesContextPathFromExistingTargetBeforePrefixing() {
        assertEquals("/JAVAfinal/checkout.jsp",
                AuthServlet.getLoginRedirect("/JAVAfinal", "/JAVAfinal/checkout.jsp"));
    }

    @Test
    public void rejectsProtocolRelativeRedirects() {
        assertEquals("/JAVAfinal/",
                AuthServlet.getLoginRedirect("/JAVAfinal", "//example.com/checkout.jsp"));
    }
}
