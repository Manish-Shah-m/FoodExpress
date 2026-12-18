package com.fooddelivery.servlet;

import com.fooddelivery.dao.CartDAO;
import com.fooddelivery.dao.FoodItemDAO;
import com.fooddelivery.model.Cart;
import com.fooddelivery.model.FoodItem;
import com.fooddelivery.service.GeminiChatService;
import org.json.JSONArray;
import org.json.JSONObject;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(urlPatterns = "/chat")
public class ChatServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(ChatServlet.class.getName());
    private final FoodItemDAO foodDAO = new FoodItemDAO();
    private final CartDAO cartDAO = new CartDAO();
    private final GeminiChatService gemini = new GeminiChatService();
    private final Map<String, Deque<Long>> requestWindows = new ConcurrentHashMap<>();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        if ("clear".equals(request.getParameter("action"))) {
            session.removeAttribute("chatHistory");
            session.removeAttribute("pendingOrder");
            writeJson(response, true, "New chat started.", null);
            return;
        }

        if (!allowRequest(session.getId())) {
            writeJson(response, false, "Please wait a moment before sending another message.", null);
            return;
        }

        String message = request.getParameter("message");
        if (message == null || message.trim().isEmpty()) {
            writeJson(response, false, "Please enter a message.", null);
            return;
        }
        message = message.trim();

        List<FoodItem> menu = foodDAO.getAllFoodItems();
        List<String> history = getHistory(session);
        String lower = message.toLowerCase(Locale.ROOT);

        JSONObject payload = new JSONObject();
        try {
            if (lower.matches(".*\\b(yes|confirm|add it|go ahead)\\b.*")) {
                PendingOrder pending = (PendingOrder) session.getAttribute("pendingOrder");
                if (pending == null || pending.items.isEmpty()) {
                    String reply = "There is no pending order to add. Tell me what you would like first.";
                    updateHistory(session, message, reply);
                    writeJson(response, true, reply, payload);
                    return;
                }
                if (session.getAttribute("customerId") == null) {
                    String reply = "Please sign in before I add items to your cart.";
                    payload.put("loginRequired", true);
                    updateHistory(session, message, reply);
                    writeJson(response, false, reply, payload);
                    return;
                }

                String cartKey = getCartKey(session);
                BigDecimal total = BigDecimal.ZERO;
                JSONArray items = new JSONArray();
                for (PendingItem item : pending.items) {
                    FoodItem current = foodDAO.getFoodItemById(item.itemId);
                    if (current == null || !current.isAvailable()) continue;
                    if (!cartDAO.addToCart(new Cart(cartKey, current.getItemId(), item.quantity))) {
                        throw new IllegalStateException("I couldn't add the items to your cart. Please try again.");
                    }
                    BigDecimal subtotal = current.getPrice().multiply(BigDecimal.valueOf(item.quantity));
                    total = total.add(subtotal);
                    JSONObject line = new JSONObject();
                    line.put("itemId", current.getItemId());
                    line.put("name", current.getName());
                    line.put("quantity", item.quantity);
                    line.put("price", current.getPrice());
                    line.put("subtotal", subtotal);
                    items.put(line);
                }
                payload.put("items", items);
                payload.put("total", total);
                payload.put("cartAdded", true);
                payload.put("cartCount", cartDAO.getCartItemCount(cartKey));
                session.removeAttribute("pendingOrder");
                String reply = "Your items have been successfully added to your cart! " +
                        "The validated total is Rs. " + total.setScale(2, BigDecimal.ROUND_HALF_UP) +
                        ". You can review your order and proceed to checkout.";
                updateHistory(session, message, reply);
                writeJson(response, true, reply, payload);
                return;
            }

            if (lower.matches(".*\\b(remove|delete|take out)\\b.*")) {
                if (session.getAttribute("customerId") == null) {
                    writeJson(response, false, "Please sign in to manage your cart.", null);
                    return;
                }
                for (FoodItem item : menu) {
                    if (matchesItem(message, item)) {
                        boolean removed = cartDAO.removeCartItem(getCartKey(session), item.getItemId());
                        String reply = removed ? item.getName() + " was removed from your cart."
                                : "That item was not found in your cart.";
                        updateHistory(session, message, reply);
                        writeJson(response, true, reply, null);
                        return;
                    }
                }
            }

            if (lower.contains("cart total") || lower.contains("current order total") || lower.contains("my total")) {
                BigDecimal total = getCartTotal(cartDAO.getCartItems(getCartKey(session)));
                String reply = "Your current cart total is Rs. " + total.setScale(2, BigDecimal.ROUND_HALF_UP) + ".";
                updateHistory(session, message, reply);
                writeJson(response, true, reply, null);
                return;
            }

            PendingOrder pending = parsePendingOrder(message, menu);
            if (pending != null && !pending.items.isEmpty()) {
                BigDecimal total = BigDecimal.ZERO;
                JSONArray items = new JSONArray();
                JSONArray unavailable = new JSONArray();
                String customizationNotice = "";
                for (PendingItem pendingItem : pending.items) {
                    FoodItem item = foodDAO.getFoodItemById(pendingItem.itemId);
                    if (item == null || !item.isAvailable()) {
                        unavailable.put(pendingItem.requestedName);
                        continue;
                    }
                    BigDecimal subtotal = item.getPrice().multiply(BigDecimal.valueOf(pendingItem.quantity));
                    total = total.add(subtotal);
                    JSONObject line = new JSONObject();
                    line.put("itemId", item.getItemId());
                    line.put("name", item.getName());
                    line.put("quantity", pendingItem.quantity);
                    line.put("price", item.getPrice());
                    line.put("subtotal", subtotal);
                    line.put("customization", pendingItem.customization);
                    items.put(line);

                    if (pendingItem.customization != null) {
                        String options = item.getCustomizations() == null ? "" : item.getCustomizations().toLowerCase();
                        if (!options.contains(pendingItem.customization.toLowerCase())) {
                            customizationNotice += " " + item.getName() + " does not list '" +
                                    pendingItem.customization + "' as a supported customization.";
                        }
                    }
                }
                session.setAttribute("pendingOrder", pending);
                payload.put("items", items);
                payload.put("total", total);
                payload.put("requiresConfirmation", true);
                payload.put("unavailable", unavailable);

                StringBuilder reply = new StringBuilder("I've prepared your order:\n");
                for (int i = 0; i < items.length(); i++) {
                    JSONObject line = items.getJSONObject(i);
                    reply.append("- ").append(line.getInt("quantity")).append(" x ")
                            .append(line.getString("name")).append(" - Rs. ")
                            .append(line.getBigDecimal("subtotal")).append("\n");
                }
                reply.append("Total: Rs. ").append(total.setScale(2, BigDecimal.ROUND_HALF_UP)).append(".")
                        .append(customizationNotice).append(" Shall I add this to your cart?");
                updateHistory(session, message, reply.toString());
                writeJson(response, true, reply.toString(), payload);
                return;
            }

            String reply = gemini.chat(menu, history, message);
            JSONArray recommendations = new JSONArray();
            for (FoodItem item : menu) {
                if (item.isAvailable() && item.getName() != null && !item.getName().trim().isEmpty() &&
                        reply.toLowerCase(Locale.ROOT).contains(item.getName().toLowerCase(Locale.ROOT))) {
                    JSONObject recommendation = new JSONObject();
                    recommendation.put("itemId", item.getItemId());
                    recommendation.put("name", item.getName());
                    recommendations.put(recommendation);
                }
            }
            payload.put("recommendations", recommendations);
            updateHistory(session, message, reply);
            writeJson(response, true, reply, payload);
        } catch (IllegalStateException e) {
            writeJson(response, false, e.getMessage(), null);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "FoodExpress AI request failed", e);
            writeJson(response, false, "The assistant encountered an error. Please try again.", null);
        }
    }

    private PendingOrder parsePendingOrder(String message, List<FoodItem> menu) {
        String lower = message.toLowerCase(Locale.ROOT);
        if (!lower.matches(".*\\b(add|order|give|want|have|i'll|ill)\\b.*") &&
                !lower.matches(".*\\b(one|two|three|four|five|six|seven|eight|nine|ten)\\b.*")) {
            return null;
        }

        PendingOrder result = new PendingOrder();
        String customization = lower.contains("less spicy") ? "Less spicy"
                : lower.contains("extra spicy") ? "Extra spicy" : null;
        boolean hasSpicyChickenMomo = menu.stream()
                .anyMatch(item -> item.getName().equalsIgnoreCase("Spicy Chicken Momo"));

        for (FoodItem item : menu) {
            if (!matchesItem(message, item)) continue;
            if (item.getName().toLowerCase(Locale.ROOT).contains("momo") &&
                    !lower.contains("chicken") && !lower.contains("veg") &&
                    ((hasSpicyChickenMomo && !item.getName().equalsIgnoreCase("Spicy Chicken Momo")) ||
                     (!hasSpicyChickenMomo && !item.getName().toLowerCase(Locale.ROOT).contains("chicken")))) {
                continue;
            }
            int quantity = quantityForItem(message, item);
            result.items.add(new PendingItem(item, quantity, customization, item.getName()));
        }
        return result.items.isEmpty() ? null : result;
    }

    private int quantityForItem(String message, FoodItem item) {
        String lower = message.toLowerCase(Locale.ROOT);
        String name = item.getName().toLowerCase(Locale.ROOT);
        String[] words = name.split("\\s+");
        Pattern numberPattern = Pattern.compile("(\\d+)\\s*(?:x\\s*)?" +
                Pattern.quote(words[words.length - 1]) + "|" +
                "(one|two|three|four|five|six|seven|eight|nine|ten)\\s*(?:x\\s*)?" +
                Pattern.quote(words[words.length - 1]));
        Matcher matcher = numberPattern.matcher(lower);
        if (matcher.find()) {
            if (matcher.group(1) != null) return Math.min(20, Math.max(1, Integer.parseInt(matcher.group(1))));
            return wordNumber(matcher.group(2));
        }
        Matcher exact = Pattern.compile("(\\d+)\\s*(?:x\\s*)?" + Pattern.quote(name)).matcher(lower);
        if (exact.find()) return Math.min(20, Math.max(1, Integer.parseInt(exact.group(1))));
        Matcher wordExact = Pattern.compile("(one|two|three|four|five|six|seven|eight|nine|ten)\\s*(?:x\\s*)?" +
                Pattern.quote(name)).matcher(lower);
        if (wordExact.find()) return wordNumber(wordExact.group(1));
        return lower.contains("two ") && name.contains("momo") ? 2 : 1;
    }

    private int wordNumber(String word) {
        if (word == null) return 1;
        switch (word) {
            case "one": return 1;
            case "two": return 2;
            case "three": return 3;
            case "four": return 4;
            case "five": return 5;
            case "six": return 6;
            case "seven": return 7;
            case "eight": return 8;
            case "nine": return 9;
            case "ten": return 10;
            default: return 1;
        }
    }

    private boolean matchesItem(String message, FoodItem item) {
        String lower = message.toLowerCase(Locale.ROOT);
        String name = item.getName().toLowerCase(Locale.ROOT);
        if (lower.contains(name)) return true;
        if (name.contains("momo") && lower.contains("momo")) {
            if (lower.contains("chicken") && name.contains("chicken")) return true;
            if (lower.contains("veg") && name.contains("veg")) return true;
            if (!lower.contains("chicken") && !lower.contains("veg")) return true;
        }
        String[] terms = name.replace("(veg)", "").replace("(chicken)", "").trim().split("\\s+");
        int matches = 0;
        for (String term : terms) if (term.length() > 2 && lower.contains(term)) matches++;
        return matches >= Math.min(2, terms.length);
    }

    private FoodItem findItemByName(List<FoodItem> menu, String name) {
        for (FoodItem item : menu) if (item.getName().equals(name)) return item;
        return null;
    }

    private BigDecimal getCartTotal(List<Cart> items) {
        BigDecimal total = BigDecimal.ZERO;
        for (Cart item : items) if (item.getSubtotal() != null) total = total.add(item.getSubtotal());
        return total;
    }

    @SuppressWarnings("unchecked")
    private List<String> getHistory(HttpSession session) {
        Object history = session.getAttribute("chatHistory");
        return history instanceof List ? (List<String>) history : new ArrayList<>();
    }

    private void updateHistory(HttpSession session, String user, String assistant) {
        List<String> history = getHistory(session);
        history.add(user);
        history.add(assistant);
        while (history.size() > 12) history.remove(0);
        session.setAttribute("chatHistory", history);
    }

    private boolean allowRequest(String sessionId) {
        long now = System.currentTimeMillis();
        Deque<Long> times = requestWindows.computeIfAbsent(sessionId, k -> new ArrayDeque<>());
        synchronized (times) {
            while (!times.isEmpty() && now - times.peekFirst() > 60000) times.removeFirst();
            if (times.size() >= 20) return false;
            times.addLast(now);
            return true;
        }
    }

    private String getCartKey(HttpSession session) {
        Object key = session.getAttribute("cartKey");
        return key instanceof String ? (String) key : session.getId();
    }

    private void writeJson(HttpServletResponse response, boolean ok, String message, JSONObject payload)
            throws IOException {
        JSONObject json = new JSONObject();
        json.put("ok", ok);
        json.put("message", message);
        if (payload != null) json.put("data", payload);
        response.getWriter().write(json.toString());
    }

    private static class PendingOrder {
        final List<PendingItem> items = new ArrayList<>();
    }

    private static class PendingItem {
        final int itemId;
        final int quantity;
        final String customization;
        final String requestedName;

        PendingItem(FoodItem item, int quantity, String customization, String requestedName) {
            this.itemId = item.getItemId();
            this.quantity = quantity;
            this.customization = customization;
            this.requestedName = requestedName;
        }
    }
}
