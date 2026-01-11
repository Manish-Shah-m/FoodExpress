package com.fooddelivery.servlet;

import com.fooddelivery.dao.FoodItemDAO;
import com.fooddelivery.model.FoodItem;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/updateFood")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
public class UpdateFoodServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(UpdateFoodServlet.class.getName());
    private static final String UPLOAD_DIRECTORY = "uploads";
    private FoodItemDAO foodItemDAO;

    @Override
    public void init() throws ServletException {
        foodItemDAO = new FoodItemDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("admin") == null) {
            response.sendRedirect("adminLogin.jsp");
            return;
        }

        try {
            int itemId = Integer.parseInt(request.getParameter("itemId"));
            String name = request.getParameter("name");
            String description = request.getParameter("description");
            String priceStr = request.getParameter("price");
            String category = request.getParameter("category");
            String currentImage = request.getParameter("currentImage");

            if (isNullOrEmpty(name) || isNullOrEmpty(priceStr) || isNullOrEmpty(category)) {
                request.setAttribute("error", "All fields are required");
                request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
                return;
            }

            BigDecimal price = new BigDecimal(priceStr);
            String fileName = processFileUpload(request, currentImage);

            FoodItem foodItem = new FoodItem(itemId, name, description, price, category, fileName);
            boolean success = foodItemDAO.updateFoodItem(foodItem);

            if (success) {
                request.setAttribute("success", "Food item updated successfully");
            } else {
                request.setAttribute("error", "Failed to update food item");
            }

        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input format");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error updating food item", e);
            request.setAttribute("error", "Error: " + e.getMessage());
        }

        request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
    }

    private String processFileUpload(HttpServletRequest request, String currentImage)
            throws IOException, ServletException {
        Part filePart = request.getPart("image");

        if (filePart != null && filePart.getSize() > 0) {
            String fileName = System.currentTimeMillis() + "_" + extractFileName(filePart);
            String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;

            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdir();
            }

            filePart.write(uploadPath + File.separator + fileName);
            return fileName;
        }

        return currentImage;
    }

    private String extractFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] items = contentDisp.split(";");

        for (String s : items) {
            if (s.trim().startsWith("filename")) {
                return s.substring(s.indexOf("=") + 2, s.length() - 1);
            }
        }
        return "file";
    }

    private boolean isNullOrEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }
}