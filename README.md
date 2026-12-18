# FoodExpress with FoodExpress AI

FoodExpress is a Java Servlet/JSP food ordering application with MySQL. It includes a customer menu, session or account cart, checkout, order history, admin dashboard, and a server-side Gemini AI ordering assistant.

## Technologies

- Java 11, Jakarta-compatible JSP/Servlets (javax namespace)
- Maven and WAR packaging
- MySQL 8
- HTML, CSS, JavaScript
- Google Gemini API via server-side REST

## Database setup

### New installation: phpMyAdmin

1. Open phpMyAdmin (normally `http://localhost/phpmyadmin`).
2. Select **SQL**.
3. Copy and run the contents of `sql/schema.sql`.
4. Verify that the `food_delivery_db` database contains `users`, `FoodItem`, `Cart`, `Orders`, and `OrderDetails`.

### Existing installation: phpMyAdmin

Do not rerun `sql/schema.sql` on an existing database because it recreates the database.

1. Open phpMyAdmin.
2. Select the existing `food_delivery_db` database.
3. Import `sql/migration_customer_ai.sql` if it has not already been applied.
4. Import `sql/migration_delivery_pricing.sql` to add delivery pricing and order snapshot fields without deleting existing records.
5. Confirm that the `delivery_pricing` table and the `delivery_fee` and `delivery_distance_km` order columns exist.

The initial delivery configuration is seeded in the database (NPR 20 base fee, NPR 15/km, NPR 30 minimum, 15 km maximum). Change these values at any time from **Admin Dashboard → Delivery Charges**. Existing orders keep their stored delivery fee; pre-migration orders have a zero delivery fee because their original charge was not recorded.

To review or change database credentials, use MySQL/phpMyAdmin to create or select the application user, then set the `DB_USER` and `DB_PASSWORD` environment variables described below.

Database credentials can be supplied with environment variables:

```powershell
$env:DB_URL="jdbc:mysql://localhost:3306/food_delivery_db?useSSL=false&serverTimezone=UTC"
$env:DB_USER="root"
$env:DB_PASSWORD="<mysql-password>"
```

## Gemini setup

Copy `.env.example` to `.env` and set a Google AI Studio API key:

```powershell
Copy-Item .env.example .env
notepad .env
```

Alternatively, set OS environment variables:

```powershell
$env:GEMINI_API_KEY="<your-api-key>"
$env:GEMINI_MODEL="gemini-3.5-flash-lite"
$env:GEMINI_FALLBACK_MODEL="gemini-3.6-flash"
```

### OpenStreetMap road-distance delivery quotes

Configure `OSM_GEOCODING_URL` and `OSM_ROUTING_URL` in `.env` or as server environment variables. They must point to a Nominatim-compatible `/search` endpoint and an OSRM-compatible `/route/v1/driving` endpoint. For example, a privately hosted stack might use `http://localhost:7070/search` and `http://localhost:5000/route/v1/driving`. Without both endpoints or a successful route response, checkout blocks delivery rather than applying a fallback charge.

Delivery addresses are personal data. Do not send them to the public Nominatim service; use a self-hosted OSM geocoder/routing service or a provider whose privacy terms explicitly permit this use. The application limits Nominatim-compatible lookups to one request per second, caches geocoded coordinates in memory, and only looks up an address after the customer pauses typing or leaves the field (not autocomplete). Public OSM services have limited capacity and no production SLA; for production, operate the configured services under your control and use a shared cache/rate limiter when scaling to multiple application instances.

The fixed route origin is the mapped Subidhanagar neighborhood center, **27.6851197, 85.3454790**. Customer addresses are geocoded through the configured OSM-compatible service and priced from OSRM driving distance. Attribute map data as **© OpenStreetMap contributors**; see [OpenStreetMap copyright and licence](https://www.openstreetmap.org/copyright).

The assistant tries the fast primary model first and switches to the backup model when Gemini responds with HTTP 429 or 503. Each request has bounded connection and response timeouts. The key is only read on the server. Never add a real key to JSP, JavaScript, source control, or this README.

## Run

```powershell
mvn clean package
```

Deploy `target/OnlineFoodDelivery.war` to Tomcat 9+ or run it through an IDE configured for Maven/Jakarta Servlet 4.

## Demo customer

- Name: `AI - Customer`
- Email: `demo.customer@foodmind.demo`
- Password: `FoodMind@123`

The listener creates this account once at application startup only if it does not already exist. The password is stored using PBKDF2-HMAC-SHA256 with a random salt.
The database must be reachable and the customer migration applied when Tomcat starts; after fixing database credentials, restart the application so the listener can seed the account.

## Authentication

Customer passwords are hashed with 120,000 PBKDF2 iterations. Login rotates the HTTP session, and protected checkout/profile/order routes require the `customer` session object. Carts use a guest session key or `user:<id>` account key after login.

## AI workflow

- `/chat` fetches the current menu from MySQL and sends it with limited conversation history to Gemini.
- Gemini only generates the conversational response. Backend code validates item matches, availability, quantities, prices, customizations, and cart totals.
- `/chat` identifies pending items and does not mutate the cart until the customer confirms ("yes", "confirm", or "go ahead").
- Confirmation requires authentication and uses the backend session customer ID.
- Chat requests are limited to 20 messages per minute per session.

## Testing

1. Run `mvn clean test`.
2. Register a customer and verify duplicate rejection, login/logout, profile updates, and password changes.
3. Login with the demo customer.
4. Open the chatbot and test:
   - "I'm hungry. I want something spicy, non-veg, under Rs. 400."
   - "Add two momos and one Coke. Make it less spicy if possible."
   - "Yes, add it."
   - "What's my current order total?"
   - "Remove the Coke from my cart."
5. Confirm that pending items are not in the cart until explicit approval, then continue through checkout and order history.

## Known limitations

- Existing guest carts migrate to account carts only for the active browser session.
- Customization choices are validated and communicated, but are not yet a separate database order-line field.
- Gemini availability depends on the configured API key and Google service quota.
