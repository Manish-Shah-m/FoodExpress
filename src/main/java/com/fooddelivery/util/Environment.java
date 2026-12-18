package com.fooddelivery.util;

import io.github.cdimascio.dotenv.Dotenv;

public final class Environment {
    private static final Environment INSTANCE = new Environment();
    private final Dotenv dotenv;

    private Environment() {
        dotenv = Dotenv.configure()
                .ignoreIfMissing()
                .directory(".")
                .systemProperties()
                .load();
    }

    public static Environment getInstance() {
        return INSTANCE;
    }

    public String get(String name) {
        String systemValue = System.getenv(name);
        if (systemValue != null && !systemValue.trim().isEmpty()) {
            return systemValue;
        }
        try {
            return dotenv.get(name);
        } catch (Exception e) {
            return null;
        }
    }

    public String getOrDefault(String name, String defaultValue) {
        String value = get(name);
        return value == null || value.trim().isEmpty() ? defaultValue : value;
    }
}
