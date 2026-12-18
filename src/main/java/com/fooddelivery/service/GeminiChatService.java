package com.fooddelivery.service;

import com.fooddelivery.model.FoodItem;
import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.List;

public class GeminiChatService {
    private final String apiKey;
    private final String model;
    private final String fallbackModel;

    public GeminiChatService() {
        com.fooddelivery.util.Environment environment =
                com.fooddelivery.util.Environment.getInstance();
        this.apiKey = environment.get("GEMINI_API_KEY");
        this.model = environment.getOrDefault("GEMINI_MODEL", "gemini-3.5-flash-lite");
        this.fallbackModel = environment.getOrDefault("GEMINI_FALLBACK_MODEL", "gemini-3.6-flash");
    }

    public String chat(List<FoodItem> menu, List<String> history, String customerMessage) {
        if (apiKey == null || apiKey.trim().isEmpty()) {
            throw new IllegalStateException("GEMINI_API_KEY is not configured");
        }

        JSONObject request = buildRequest(menu, history, customerMessage);
        try {
            return generateContent(model, request);
        } catch (ModelBusyException busy) {
            if (model.equals(fallbackModel)) {
                throw new IllegalStateException("Gemini is under heavy load. Please try again shortly.", busy);
            }
            try {
                return "The primary model is busy, so I switched to the backup model. " +
                        generateContent(fallbackModel, request);
            } catch (ModelBusyException fallbackBusy) {
                throw new IllegalStateException(
                        "Both Gemini models are busy right now. Please try again shortly.", fallbackBusy);
            }
        }
    }

    private JSONObject buildRequest(List<FoodItem> menu, List<String> history, String customerMessage) {
        JSONObject request = new JSONObject();
        JSONObject system = new JSONObject();
        system.put("parts", new JSONArray().put(new JSONObject().put("text",
                "You are FoodExpress AI, a friendly restaurant ordering assistant. " +
                "Use only the supplied restaurant menu as factual menu source. Never invent food, prices, ingredients, availability, or discounts. " +
                "When recommending dishes, use each menu item's exact name so the site can highlight it and offer an add-to-cart action. " +
                "Do not surround food names with literal asterisks or Markdown markers; the site formats exact menu names for you. " +
                "Give concise recommendations and mention Rs. prices exactly. If a customization is not listed by the restaurant, say it is not supported. " +
                "Never claim that an item was added to the cart. The backend adds items only after the customer clicks an add-to-cart action or confirms a prepared order.")));
        request.put("system_instruction", system);

        JSONArray contents = new JSONArray();
        for (int i = 0; i < history.size(); i++) {
            JSONObject turn = new JSONObject();
            turn.put("role", i % 2 == 0 ? "user" : "model");
            turn.put("parts", new JSONArray().put(new JSONObject().put("text", history.get(i))));
            contents.put(turn);
        }

        JSONArray menuArray = new JSONArray();
        for (FoodItem item : menu) {
            JSONObject menuItem = new JSONObject();
            menuItem.put("itemId", item.getItemId());
            menuItem.put("name", item.getName());
            menuItem.put("description", item.getDescription());
            menuItem.put("price", item.getPrice());
            menuItem.put("category", item.getCategory());
            menuItem.put("ingredients", item.getIngredients());
            menuItem.put("dietaryClassification", item.getDietaryClassification());
            menuItem.put("spiceLevel", item.getSpiceLevel());
            menuItem.put("available", item.isAvailable());
            menuItem.put("customizations", item.getCustomizations());
            menuArray.put(menuItem);
        }
        JSONObject menuContext = new JSONObject();
        menuContext.put("role", "user");
        menuContext.put("parts", new JSONArray().put(new JSONObject().put("text",
                "CURRENT DATABASE MENU (authoritative): " + menuArray)));
        contents.put(menuContext);

        JSONObject current = new JSONObject();
        current.put("role", "user");
        current.put("parts", new JSONArray().put(new JSONObject().put("text", customerMessage)));
        contents.put(current);
        request.put("contents", contents);

        JSONObject generation = new JSONObject();
        generation.put("temperature", 0.3);
        generation.put("maxOutputTokens", 320);
        request.put("generationConfig", generation);
        return request;
    }

    private String generateContent(String selectedModel, JSONObject request) {
        HttpURLConnection connection = null;
        try {
            URL url = new URL("https://generativelanguage.googleapis.com/v1beta/models/" +
                    selectedModel + ":generateContent");
            connection = (HttpURLConnection) url.openConnection();
            connection.setRequestMethod("POST");
            connection.setConnectTimeout(5000);
            connection.setReadTimeout(8000);
            connection.setRequestProperty("Content-Type", "application/json");
            connection.setRequestProperty("x-goog-api-key", apiKey);
            connection.setDoOutput(true);

            try (OutputStream out = connection.getOutputStream()) {
                out.write(request.toString().getBytes(StandardCharsets.UTF_8));
            }

            int status = connection.getResponseCode();
            InputStream responseStream = status >= 400
                    ? connection.getErrorStream() : connection.getInputStream();
            String body = readBody(responseStream);
            if (status == 429 || status == 503) {
                throw new ModelBusyException(selectedModel, status, apiErrorMessage(body));
            }
            if (status < 200 || status >= 300) {
                throw new IllegalStateException("Gemini model '" + selectedModel +
                        "' request failed (HTTP " + status + "): " + apiErrorMessage(body));
            }

            JSONObject response = new JSONObject(body);
            JSONArray candidates = response.optJSONArray("candidates");
            if (candidates == null || candidates.isEmpty()) {
                throw new IllegalStateException("Gemini returned no answer.");
            }
            JSONObject content = candidates.getJSONObject(0).optJSONObject("content");
            JSONArray parts = content == null ? null : content.optJSONArray("parts");
            if (parts == null || parts.isEmpty()) {
                throw new IllegalStateException("Gemini returned no answer.");
            }
            StringBuilder answer = new StringBuilder();
            for (int i = 0; i < parts.length(); i++) {
                String text = parts.getJSONObject(i).optString("text", "");
                if (!text.isEmpty()) answer.append(text);
            }
            if (answer.length() == 0) throw new IllegalStateException("Gemini returned no text answer.");
            return answer.toString();
        } catch (ModelBusyException | IllegalStateException e) {
            throw e;
        } catch (Exception e) {
            throw new IllegalStateException("Gemini is temporarily unavailable. Please try again.", e);
        } finally {
            if (connection != null) connection.disconnect();
        }
    }

    private String readBody(InputStream stream) throws Exception {
        if (stream == null) return "";
        StringBuilder body = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(stream, StandardCharsets.UTF_8))) {
            String line;
            while ((line = reader.readLine()) != null) body.append(line);
        }
        return body.toString();
    }

    private String apiErrorMessage(String responseBody) {
        try {
            JSONObject error = new JSONObject(responseBody).optJSONObject("error");
            if (error != null) {
                String message = error.optString("message", "").trim();
                if (!message.isEmpty()) return message;
            }
        } catch (Exception ignored) {
            return "The provider did not return additional error details.";
        }
        return "The provider did not return additional error details.";
    }

    private static class ModelBusyException extends RuntimeException {
        ModelBusyException(String model, int status, String detail) {
            super("Gemini model '" + model + "' is busy (HTTP " + status + "): " + detail);
        }
    }
}
