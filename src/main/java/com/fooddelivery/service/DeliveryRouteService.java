package com.fooddelivery.service;

import com.fooddelivery.util.Environment;
import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DeliveryRouteService {
    // Subidhanagar neighborhood center (OpenStreetMap), used as the fixed restaurant origin.
    private static final double RESTAURANT_LATITUDE = 27.6851197;
    private static final double RESTAURANT_LONGITUDE = 85.3454790;
    private static final double MIN_DELIVERY_LATITUDE = 27.55;
    private static final double MAX_DELIVERY_LATITUDE = 27.80;
    private static final double MIN_DELIVERY_LONGITUDE = 85.20;
    private static final double MAX_DELIVERY_LONGITUDE = 85.50;
    private static final long NOMINATIM_MIN_INTERVAL_MS = 1000;
    private static final Logger LOGGER = Logger.getLogger(DeliveryRouteService.class.getName());
    private static long lastNominatimRequestAt;
    private static final Map<String, Coordinates> GEOCODE_CACHE =
            new LinkedHashMap<String, Coordinates>(128, 0.75f, true) {
                @Override
                protected boolean removeEldestEntry(Map.Entry<String, Coordinates> eldest) {
                    return size() > 5000;
                }
            };
    private static final Map<String, String> REVERSE_GEOCODE_CACHE =
            new LinkedHashMap<String, String>(128, 0.75f, true) {
                @Override
                protected boolean removeEldestEntry(Map.Entry<String, String> eldest) {
                    return size() > 5000;
                }
            };

    public long getDrivingDistanceMeters(String address) throws DeliveryRouteException {
        return getDrivingRoute(address).getDistanceMeters();
    }

    public RouteResult getDrivingRoute(String address) throws DeliveryRouteException {
        if (address == null || address.trim().length() < 8 || address.trim().length() > 255) {
            throw new DeliveryRouteException("Enter a complete delivery address in Kathmandu.");
        }

        ServiceEndpoints endpoints = getServiceEndpoints();
        Coordinates coordinates = geocode(withKathmanduContext(address.trim()), endpoints.geocodingUrl);
        long distanceMeters = route(coordinates, endpoints.routingUrl);
        return new RouteResult(address.trim(), coordinates.latitude, coordinates.longitude,
                distanceMeters, true);
    }

    public RouteResult getDrivingRoute(double latitude, double longitude) throws DeliveryRouteException {
        validateCoordinates(latitude, longitude);
        ServiceEndpoints endpoints = getServiceEndpoints();
        String address = coordinatesAsAddress(latitude, longitude);
        boolean addressResolved = false;
        try {
            String reverseGeocodedAddress = reverseGeocode(latitude, longitude, endpoints.geocodingUrl);
            if (!isBlank(reverseGeocodedAddress)) {
                address = limitAddressLength(reverseGeocodedAddress.trim());
                addressResolved = true;
            }
        } catch (DeliveryRouteException e) {
            if (!e.isServiceUnavailable()) {
                throw e;
            }
            LOGGER.log(Level.WARNING, "Unable to reverse-geocode selected delivery coordinates: {0}", e.getMessage());
        }

        long distanceMeters = route(new Coordinates(latitude, longitude), endpoints.routingUrl);
        return new RouteResult(address, latitude, longitude, distanceMeters, addressResolved);
    }

    private ServiceEndpoints getServiceEndpoints() throws DeliveryRouteException {
        String geocodingUrl = Environment.getInstance().get("OSM_GEOCODING_URL");
        String routingUrl = Environment.getInstance().get("OSM_ROUTING_URL");
        if (isBlank(geocodingUrl) || isBlank(routingUrl)) {
            throw new DeliveryRouteException(
                    "OpenStreetMap geocoding and routing services are not configured. Please contact the restaurant.", true);
        }
        return new ServiceEndpoints(geocodingUrl.trim(), routingUrl.trim());
    }

    private Coordinates geocode(String address, String endpoint) throws DeliveryRouteException {
        String cacheKey = sha256(address.toLowerCase(Locale.ROOT).replaceAll("\\s+", " "));
        synchronized (GEOCODE_CACHE) {
            Coordinates cached = GEOCODE_CACHE.get(cacheKey);
            if (cached != null) {
                return cached;
            }
        }

        waitForNominatimInterval();
        synchronized (GEOCODE_CACHE) {
            Coordinates cached = GEOCODE_CACHE.get(cacheKey);
            if (cached != null) {
                return cached;
            }
        }
        String searchUrl = searchEndpoint(endpoint);
        String url = searchUrl
                + (searchUrl.contains("?") ? "&" : "?")
                + "format=jsonv2&limit=1&countrycodes=np"
                + "&viewbox=85.20,27.80,85.50,27.55&bounded=1"
                + "&q=" + encode(address);
        JSONObject result;
        try {
            String body = get(url, true);
            JSONArray matches = new JSONArray(body);
            if (matches.length() == 0) {
                throw new DeliveryRouteException(
                        "We could not find this delivery address in Nepal. Check the address and try again.");
            }
            result = matches.getJSONObject(0);
            double latitude = Double.parseDouble(result.getString("lat"));
            double longitude = Double.parseDouble(result.getString("lon"));
            if (!Double.isFinite(latitude) || !Double.isFinite(longitude)
                    || latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
                throw new DeliveryRouteException("The delivery address returned invalid map coordinates.");
            }

            validateCoordinates(latitude, longitude);
            Coordinates coordinates = new Coordinates(latitude, longitude);
            synchronized (GEOCODE_CACHE) {
                GEOCODE_CACHE.put(cacheKey, coordinates);
            }
            return coordinates;
        } catch (DeliveryRouteException e) {
            throw e;
        } catch (IOException | RuntimeException e) {
            throw new DeliveryRouteException("Unable to find the delivery address using OpenStreetMap right now.", e, true);
        }
    }

    private String reverseGeocode(double latitude, double longitude, String endpoint)
            throws DeliveryRouteException {
        String cacheKey = String.format(Locale.ROOT, "%.7f,%.7f", latitude, longitude);
        synchronized (REVERSE_GEOCODE_CACHE) {
            String cached = REVERSE_GEOCODE_CACHE.get(cacheKey);
            if (cached != null) {
                return cached;
            }
        }

        waitForNominatimInterval();
        String reverseUrl = reverseEndpoint(endpoint);
        String url = reverseUrl
                + (reverseUrl.contains("?") ? "&" : "?")
                + "format=jsonv2&zoom=18&addressdetails=1"
                + "&lat=" + encode(Double.toString(latitude))
                + "&lon=" + encode(Double.toString(longitude));
        try {
            JSONObject result = new JSONObject(get(url, true));
            String address = result.optString("display_name", "").trim();
            if (!isBlank(address)) {
                address = limitAddressLength(address);
                synchronized (REVERSE_GEOCODE_CACHE) {
                    REVERSE_GEOCODE_CACHE.put(cacheKey, address);
                }
            }
            return address;
        } catch (DeliveryRouteException e) {
            throw e;
        } catch (IOException | RuntimeException e) {
            throw new DeliveryRouteException(
                    "Unable to look up the selected location address using OpenStreetMap.", e, true);
        }
    }

    private String searchEndpoint(String endpoint) {
        String normalized = endpoint.replaceAll("/+$", "");
        if (normalized.endsWith("/search")) {
            return normalized;
        }
        return normalized + "/search";
    }

    private String reverseEndpoint(String endpoint) {
        String normalized = endpoint.replaceAll("/+$", "");
        if (normalized.endsWith("/search")) {
            normalized = normalized.substring(0, normalized.length() - "/search".length());
        }
        return normalized + "/reverse";
    }

    private void validateCoordinates(double latitude, double longitude) throws DeliveryRouteException {
        if (!Double.isFinite(latitude) || !Double.isFinite(longitude)
                || latitude < MIN_DELIVERY_LATITUDE || latitude > MAX_DELIVERY_LATITUDE
                || longitude < MIN_DELIVERY_LONGITUDE || longitude > MAX_DELIVERY_LONGITUDE) {
            throw new DeliveryRouteException(
                    "Choose a delivery location within the Kathmandu service area.");
        }
    }

    private String coordinatesAsAddress(double latitude, double longitude) {
        return String.format(Locale.ROOT, "Location %.6f, %.6f", latitude, longitude);
    }

    private String limitAddressLength(String address) {
        return address.length() > 255 ? address.substring(0, 255) : address;
    }

    private long route(Coordinates destination, String endpoint) throws DeliveryRouteException {
        String coordinates = RESTAURANT_LONGITUDE + "," + RESTAURANT_LATITUDE + ";"
                + destination.longitude + "," + destination.latitude;
        String url = endpoint.replaceAll("/+$", "") + "/" + coordinates
                + "?overview=false&steps=false&alternatives=false";
        try {
            JSONObject response = new JSONObject(get(url, false));
            String code = response.optString("code");
            if ("NoRoute".equals(code) || "NoSegment".equals(code)) {
                throw new DeliveryRouteException(
                        "No driving route was found for this address. Check the address and try again.");
            }
            if (!"Ok".equals(code)) {
                throw new DeliveryRouteException(
                        "The OpenStreetMap routing service could not calculate a route. Please try again.", true);
            }
            JSONArray routes = response.optJSONArray("routes");
            if (routes == null || routes.length() == 0) {
                throw new DeliveryRouteException(
                        "No driving route was found for this address. Check the address and try again.");
            }
            double meters = routes.getJSONObject(0).getDouble("distance");
            if (!Double.isFinite(meters) || meters < 0 || meters > Long.MAX_VALUE) {
                throw new DeliveryRouteException("The routing service returned an invalid road distance.", true);
            }
            return Math.round(meters);
        } catch (DeliveryRouteException e) {
            throw e;
        } catch (IOException | RuntimeException e) {
            throw new DeliveryRouteException(
                    "Unable to calculate the driving distance using OpenStreetMap right now.", e, true);
        }
    }

    private String get(String url, boolean geocoding) throws IOException, DeliveryRouteException {
        HttpURLConnection connection = null;
        try {
            connection = (HttpURLConnection) new URL(url).openConnection();
            connection.setRequestMethod("GET");
            connection.setConnectTimeout(5000);
            connection.setReadTimeout(8000);
            connection.setRequestProperty("Accept", "application/json");
            connection.setRequestProperty("User-Agent",
                    "FoodExpress/1.0 (+https://github.com/Manish-Shah-m/JAVAFOOD)");

            int statusCode = connection.getResponseCode();
            if (statusCode == 429) {
                throw new DeliveryRouteException(
                        "The OpenStreetMap service is busy. Please try again shortly.", true);
            }
            if (statusCode < 200 || statusCode >= 300) {
                throw new DeliveryRouteException(
                        geocoding
                                ? "OpenStreetMap address lookup is temporarily unavailable."
                                : "OpenStreetMap routing is temporarily unavailable.",
                        true);
            }
            return readResponse(connection.getInputStream());
        } finally {
            if (connection != null) {
                connection.disconnect();
            }
        }
    }

    private void waitForNominatimInterval() throws DeliveryRouteException {
        synchronized (DeliveryRouteService.class) {
            long waitMillis = NOMINATIM_MIN_INTERVAL_MS
                    - (System.currentTimeMillis() - lastNominatimRequestAt);
            if (waitMillis > 0) {
                try {
                    Thread.sleep(waitMillis);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    throw new DeliveryRouteException(
                            "OpenStreetMap address lookup was interrupted. Please try again.", e, true);
                }
            }
            lastNominatimRequestAt = System.currentTimeMillis();
        }
    }

    private String withKathmanduContext(String address) {
        String destination = address;
        String lowerCase = address.toLowerCase(Locale.ROOT);
        if (!lowerCase.contains("kathmandu")) {
            destination += ", Kathmandu";
        }
        if (!lowerCase.contains("nepal")) {
            destination += ", Nepal";
        }
        return destination;
    }

    private String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    private String sha256(String value) throws DeliveryRouteException {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
            StringBuilder key = new StringBuilder(digest.length * 2);
            for (byte item : digest) {
                key.append(String.format("%02x", item & 0xff));
            }
            return key.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new DeliveryRouteException("Unable to prepare the OpenStreetMap address lookup.", e, true);
        }
    }

    private String readResponse(InputStream inputStream) throws IOException {
        StringBuilder body = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(inputStream, StandardCharsets.UTF_8))) {
            String line;
            while ((line = reader.readLine()) != null) {
                body.append(line);
                if (body.length() > 65536) {
                    throw new IOException("Map service response exceeded the size limit");
                }
            }
        }
        return body.toString();
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private static final class Coordinates {
        private final double latitude;
        private final double longitude;

        private Coordinates(double latitude, double longitude) {
            this.latitude = latitude;
            this.longitude = longitude;
        }
    }

    private static final class ServiceEndpoints {
        private final String geocodingUrl;
        private final String routingUrl;

        private ServiceEndpoints(String geocodingUrl, String routingUrl) {
            this.geocodingUrl = geocodingUrl;
            this.routingUrl = routingUrl;
        }
    }

    public static final class RouteResult {
        private final String address;
        private final double latitude;
        private final double longitude;
        private final long distanceMeters;
        private final boolean addressResolved;

        RouteResult(String address, double latitude, double longitude, long distanceMeters,
                    boolean addressResolved) {
            this.address = address;
            this.latitude = latitude;
            this.longitude = longitude;
            this.distanceMeters = distanceMeters;
            this.addressResolved = addressResolved;
        }

        public String getAddress() { return address; }
        public double getLatitude() { return latitude; }
        public double getLongitude() { return longitude; }
        public long getDistanceMeters() { return distanceMeters; }
        public boolean isAddressResolved() { return addressResolved; }
    }

    public static class DeliveryRouteException extends Exception {
        private final boolean serviceUnavailable;

        public DeliveryRouteException(String message) {
            super(message);
            this.serviceUnavailable = false;
        }

        public DeliveryRouteException(String message, boolean serviceUnavailable) {
            super(message);
            this.serviceUnavailable = serviceUnavailable;
        }

        public DeliveryRouteException(String message, Throwable cause, boolean serviceUnavailable) {
            super(message, cause);
            this.serviceUnavailable = serviceUnavailable;
        }

        public boolean isServiceUnavailable() {
            return serviceUnavailable;
        }
    }
}
