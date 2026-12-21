# FoodExpress

FoodExpress is a Java/JSP food-ordering web application for browsing a restaurant menu, managing a cart, placing delivery orders, and administering menu items and delivery pricing. It uses MySQL for persistent data and supports road-distance delivery quotes with an interactive OpenStreetMap-based checkout map.

## Project objectives

- Provide a straightforward customer flow from menu browsing through checkout and order history.
- Keep order and delivery-fee calculations on the server.
- Let administrators manage menu availability, order status, and delivery pricing.
- Use open map data and configurable geocoding/routing services instead of Google Maps.
- Keep the existing Servlet/JSP, Maven WAR, and MySQL architecture.

## Features

### Customer

- Customer registration, login, logout, profile updates, and password changes.
- Menu browsing, search, categories, item details, and availability.
- Session/account cart operations and cart transfer on login.
- Checkout with manual address lookup or an interactive map.
- Map click, draggable delivery marker, and browser current-location selection.
- Nominatim-compatible forward/reverse geocoding and OSRM-compatible driving-distance quotes.
- Server-calculated delivery fees, maximum-distance enforcement, and saved order pricing/location snapshots.
- Order history and order-item details on the account page.
- Optional server-side Gemini ordering assistant.

### Administrator

- Separate admin login and dashboard.
- Food item create/edit/delete and availability management.
- Order list and status updates (`Pending`, `Dispatched`, `Cancelled`).
- Delivery pricing configuration: base fee, per-kilometre rate, minimum fee, maximum distance, and service enablement.

There is no inventory quantity/stock field, customer-management module, or integrated payment gateway in the current schema. Checkout records a selected payment method; it does not process a payment.

## Technology stack

| Area | Technology |
|---|---|
| Backend | Java 11, Java Servlets (`javax.servlet`), JSP |
| Container | Apache Tomcat 9.x; the project uses the `javax` API and is not a Tomcat 10/Jakarta application |
| Build | Maven WAR packaging |
| Database | MySQL 8 and JDBC Connector/J 8.0.33 |
| Frontend | HTML, CSS, JavaScript |
| Interactive map | Leaflet 1.9.4 and OpenStreetMap raster tiles |
| Geocoding | Nominatim-compatible search and reverse-geocoding endpoint |
| Driving routes | OSRM-compatible `/route/v1/driving` endpoint |
| JSON | `org.json` |
| Environment | `dotenv-java` |
| Optional AI | Gemini REST API, accessed server-side |
| Tests | JUnit 4 |

## Project structure

```text
.
├── .env.example
├── pom.xml
├── README.md
├── sql/
│   ├── schema.sql
│   ├── migration_customer_ai.sql
│   ├── migration_delivery_pricing.sql
│   └── migration_delivery_coordinates.sql
├── src/
│   ├── main/
│   │   ├── java/com/fooddelivery/
│   │   │   ├── dao/          # JDBC access for users, food, carts, orders, pricing
│   │   │   ├── model/        # User, FoodItem, Cart, Order, DeliveryQuote, etc.
│   │   │   ├── restaurant/   # Standalone restaurant entry point
│   │   │   ├── service/      # Delivery pricing/routing and Gemini integration
│   │   │   ├── servlet/      # Authentication, cart, checkout, admin, quote endpoints
│   │   │   └── util/         # Environment and password utilities
│   │   └── webapp/
│   │       ├── css/style.css
│   │       ├── js/app.js
│   │       ├── uploads/
│   │       ├── WEB-INF/web.xml
│   │       └── *.jsp         # Customer and administrator pages
│   └── test/java/com/fooddelivery/
│       ├── service/          # Delivery-fee and quote-service tests
│       └── servlet/          # Authentication redirect tests
├── web/                      # Additional legacy static CSS/JS files
└── target/                   # Generated Maven/Tomcat build output
```

`src/main/webapp` is the Maven WAR web root. `target/` is generated output and should not be edited as the source of truth. The separate `web/` directory is not the Maven WAR web root.

Important endpoints/pages:

- `/auth` handles customer registration, login, profile, password, and logout actions.
- `/cart` handles cart mutations.
- `/checkout` validates and places an order.
- `/deliveryQuote` accepts an authenticated POST and returns a server-calculated delivery quote as JSON.
- `/deliveryPricing` saves administrator delivery settings.
- `/adminLogin`, `/addFood`, `/updateFood`, `/deleteFood`, and `/updateOrderStatus` are administrator operations.
- `checkout.jsp`, `profile.jsp`, and `orders.jsp` are customer pages; `orders.jsp` forwards to the account page.

## Application architecture

The application follows the existing layered structure:

1. **Presentation:** JSP pages render forms, menu/cart/order information, and account/dashboard views.
2. **Servlet/controller:** Servlets validate requests, manage sessions, call services/DAOs, and select redirects or JSP forwards.
3. **Service:** Delivery services geocode addresses, request driving routes, apply current pricing, validate the configured radius, and build quotes. The Gemini service owns server-side AI requests.
4. **DAO:** JDBC DAOs use prepared statements for database queries and order transactions.
5. **Model:** Java model objects carry users, cart entries, food items, orders, pricing, and delivery quotes.
6. **Database:** MySQL stores accounts, food, carts, orders, order lines, and the singleton delivery-pricing row.

The checkout quote endpoint and final order submission both recalculate the route and fee on the backend. The browser does not submit an authoritative distance or charge. At order insert time, the DAO locks and checks the current pricing configuration; an order whose quote is stale must be reviewed again.

## Database design and relationships

The following entities are defined by `sql/schema.sql` and the additive migrations:

| Table | Purpose and key columns |
|---|---|
| `Admin` | Separate administrator accounts (`admin_id`, `username`, `password`). It has no foreign-key relationship to another table. |
| `users` | Customer account details, role/status, password hash, and timestamps. |
| `FoodItem` | Menu details, price/category/image, ingredients, dietary classification, spice level, availability, and customizations. There is no stock quantity. |
| `Cart` | Session/account cart rows (`session_id`, optional `user_id`, `item_id`, quantity, customization). |
| `Orders` | Customer and delivery snapshot, total, payment-method label, date/status, delivery fee/distance, and nullable delivery latitude/longitude. |
| `OrderDetails` | Order line snapshot (`order_id`, `item_id`, quantity, price). |
| `delivery_pricing` | One active configuration row (`config_id = 1`) containing base fee, per-km rate, minimum, maximum route distance, enabled state, and update time. |

The current MySQL database foreign keys are:

- `Cart.item_id` → `FoodItem.item_id` (`ON DELETE CASCADE`).
- `Cart.user_id` → `users.user_id` (`ON DELETE CASCADE`).
- `Orders.user_id` → `users.user_id` (`ON DELETE SET NULL`).
- `OrderDetails.order_id` → `Orders.order_id` (`ON DELETE CASCADE`).
- `OrderDetails.item_id` → `FoodItem.item_id` (`ON DELETE CASCADE`).

`delivery_pricing` and `Admin` are standalone tables. MySQL table-name casing can vary by operating system/configuration.
These foreign keys are declared by `schema.sql`; `migration_customer_ai.sql` adds legacy columns but does not retrofit every foreign-key constraint, so verify constraints when upgrading an older database.

```mermaid
erDiagram
    users ||--o{ Cart : owns
    FoodItem ||--o{ Cart : selected_as
    users o|--o{ Orders : places
    Orders ||--|{ OrderDetails : contains
    FoodItem ||--o{ OrderDetails : ordered_as
    Admin
    delivery_pricing
```

`Orders.delivery_fee`, `delivery_distance_km`, `delivery_latitude`, and `delivery_longitude` are snapshots. Existing orders keep their stored totals and fee values when delivery pricing changes. Pre-migration orders have no recorded delivery coordinates; their legacy fee defaults to zero.

### SQL files

- `schema.sql` creates a new development database and sample data. **It starts with `DROP DATABASE IF EXISTS food_delivery_db`; never run it against an existing database with data.**
- `migration_customer_ai.sql` adds the customer-account/cart columns and food metadata for an existing installation.
- `migration_delivery_pricing.sql` adds the pricing table and delivery fee/distance order columns.
- `migration_delivery_coordinates.sql` adds nullable order latitude/longitude columns without changing existing orders.

For an existing database, inspect which migrations are already applied and run only the missing additive migrations, in this order: customer, delivery pricing, delivery coordinates. The migrations preserve existing order rows.

## Customer workflow

```mermaid
flowchart TD
    A[Register or sign in] --> B[Browse and search menu]
    B --> C[Add items to cart]
    C --> D[Review cart]
    D --> E[Open checkout]
    E --> F{Choose location}
    F -->|Type address| G[Submit address lookup]
    F -->|Map/geolocation| H[Select coordinates]
    G --> I[Backend geocodes and routes]
    H --> I
    I --> J[Backend applies current pricing and radius]
    J --> K[Review distance, fee, and total]
    K --> L[Submit order]
    L --> M[Backend recalculates and saves order snapshots]
    M --> N[Confirmation and order history]
    N --> O[Manage profile]
```

The profile/account page includes derived order counts, in-progress counts, total spend excluding cancelled orders, profile/password forms, and order history. It uses the existing user-scoped order-detail query.

## Administrator workflow

```mermaid
flowchart TD
    A[Admin login] --> B[Admin dashboard]
    B --> C[Create, edit, or delete food]
    B --> D[Change item availability]
    B --> E[Review orders and update status]
    B --> F[Configure delivery pricing]
    F --> G[New quotes use saved pricing]
```

## OpenStreetMap checkout map and delivery pricing

- Leaflet renders a responsive map in `checkout.jsp`; OpenStreetMap tiles provide the basemap and the map includes required contributor attribution.
- Customers can submit a manually typed address, click the map, drag the marker, or request the browser's current location.
- Address lookup runs on explicit submit or field blur, not as autocomplete. Public Nominatim autocomplete is not implemented.
- The authenticated browser sends an address or selected coordinates to `/deliveryQuote`. The Java server performs forward/reverse geocoding and asks OSRM for the road route from the fixed restaurant origin at **27.6851197, 85.3454790**.
- The backend validates coordinate bounds, route availability, current delivery enablement, and maximum road distance. It calculates `base fee + road km × per-km rate`, applies the minimum, and rounds the fee to two decimal places.
- The response includes the resolved address, selected coordinates, road distance, and fee for display. These browser values are not trusted during order placement; `/checkout` calls the server quote service again.
- Successful orders store the validated address, latitude/longitude, distance, delivery fee, and total. The configured pricing row is checked under lock before inserting the order.

### Mapping endpoint configuration

Set both variables in `.env` or in the Tomcat process environment:

| Variable | Example | Required for |
|---|---|---|
| `OSM_GEOCODING_URL` | `https://nominatim.openstreetmap.org/search` | Address lookup and map reverse-geocoding |
| `OSM_ROUTING_URL` | `https://router.project-osrm.org/route/v1/driving` | Driving distance |

The example endpoints are public demo services for local development. They have usage limits and no production SLA; customer delivery addresses are sent to the configured geocoding service. For production, use a self-hosted service or a provider whose service/privacy terms explicitly permit this traffic. Follow Nominatim's rate and identification policy, cache appropriately, and comply with the OpenStreetMap tile usage policy. The application spaces Nominatim requests and maintains an in-memory cache per JVM; this is not a shared distributed rate limiter.

The Leaflet library and map tiles require network access. If the map tiles fail, customers can still enter an address and request a quote when the geocoding/routing services are available. No Google Maps or paid mapping SDK is used.

## Installation and setup (Windows)

### Prerequisites

- JDK 11.
- MySQL 8.
- Apache Tomcat 9.x.
- Maven 3.x.
- IntelliJ IDEA (optional; SmartTomcat can run the web root during development).

Verify Java and Maven from PowerShell:

```powershell
java -version
mvn -version
```

### Database

For a **new disposable development database**, import `sql/schema.sql` through phpMyAdmin or a MySQL client. That script drops and recreates `food_delivery_db`, so verify the target before running it.

For an **existing database**, do not run `schema.sql`. Select `food_delivery_db` in phpMyAdmin and import only the missing migration files listed above. Existing orders are retained.

### Environment

Copy the safe template and set local credentials and configuration:

```powershell
Copy-Item .env.example .env
notepad .env
```

`DB_PASSWORD` must be your local MySQL password. Keep `.env` untracked; `.gitignore` excludes it. Never paste real passwords or API keys into source files or documentation.

The Java `Environment` helper loads `.env` relative to the JVM working directory and prefers process environment variables. In IntelliJ, set the run configuration's working directory to the project root, or configure the variables in the Tomcat process environment.

### Build and tests

From the project root:

```powershell
mvn clean test
mvn package
```

The WAR output is `target\OnlineFoodDelivery.war`. `mvn package` compiles the Java 11 source, runs tests, and packages the web application.

### Run through IntelliJ/SmartTomcat

Use JDK 11, Tomcat 9, the project root as the working directory, `src\main\webapp` as the web root, and `target\classes` as `/WEB-INF/classes`. This workspace's SmartTomcat configuration uses context path `/JAVAfinal` on port `8081`:

```text
http://localhost:8081/JAVAfinal/
```

If a different context path or port is selected in the run configuration, use that configured value.

### Deploy the WAR to standalone Tomcat

Set the environment for the Tomcat process, copy the WAR, and start Tomcat:

```powershell
$env:JAVA_HOME = "C:\Program Files\Java\jdk-11"
$env:CATALINA_HOME = "C:\apache-tomcat-9.0.106"
$env:DB_URL = "jdbc:mysql://localhost:3306/food_delivery_db?useSSL=false&serverTimezone=UTC"
$env:DB_USER = "root"
$env:DB_PASSWORD = "<your-local-mysql-password>"
Copy-Item .\target\OnlineFoodDelivery.war "$env:CATALINA_HOME\webapps\OnlineFoodDelivery.war"
& "$env:CATALINA_HOME\bin\startup.bat"
```

Stop it with:

```powershell
& "$env:CATALINA_HOME\bin\shutdown.bat"
```

With the WAR name above, standard Tomcat uses context path `/OnlineFoodDelivery` on its configured HTTP port (Tomcat's default is `8080`):

```text
http://localhost:8080/OnlineFoodDelivery/
```

If deploying by copying files manually, copy only the contents of `src/main/webapp` into the web application root and ensure the compiled classes and dependency JARs are available under `WEB-INF`.

## Environment variables

| Variable | Required | Purpose |
|---|---|---|
| `DB_URL` | Yes | JDBC MySQL URL; local default is `jdbc:mysql://localhost:3306/food_delivery_db?useSSL=false&serverTimezone=UTC`. |
| `DB_USER` | Yes | MySQL application user. |
| `DB_PASSWORD` | Yes | MySQL application password; do not commit it. |
| `OSM_GEOCODING_URL` | Yes for delivery quotes | Nominatim-compatible search endpoint; the same service is used for reverse-geocoding selected coordinates. |
| `OSM_ROUTING_URL` | Yes for delivery quotes | OSRM-compatible driving route endpoint. |
| `GEMINI_API_KEY` | Optional | Enables the AI ordering assistant. |
| `GEMINI_MODEL` | Optional | Primary Gemini model override. |
| `GEMINI_FALLBACK_MODEL` | Optional | Fallback Gemini model override. |

Without both OSM endpoints or a successful route response, delivery checkout reports a clear error and does not apply an arbitrary fee.

## Security considerations and limitations

- Customer passwords use salted PBKDF2-HMAC-SHA256 hashes. Customer login rotates the session; checkout, profile, and order routes are protected by the customer filter.
- Order-detail lookup is scoped to the logged-in user. Delivery prices, coordinates, distance, and radius are revalidated on the backend.
- DAO queries with request-supplied values use prepared statements. Keep database and Gemini secrets in environment configuration, not JSPs or Git.
- The current legacy `Admin` table and `AdminDAO` compare administrator passwords directly, unlike customer passwords. Treat admin login as development-grade; replace it with a hashed-password scheme and rotate the seeded development credential before any production exposure.
- The current database connection class retains a development fallback. Set explicit `DB_URL`, `DB_USER`, and `DB_PASSWORD` values in deployed environments and remove local fallback credentials before production.
- Deleting a food item currently cascades to its cart rows and historical `OrderDetails` rows. Order history also reads item names/images from the current `FoodItem` row, so deleting or renaming a menu item can remove or change its historical display. Prefer archiving items instead of deleting them when retaining complete order history is required.
- Public mapping endpoints receive customer addresses/coordinates. Use private or contractually approved services in production and review retention/logging policies.
- The application has no integrated payment processor and no inventory quantity tracking. Its payment-method field is a selection stored on the order.

## Troubleshooting

| Symptom | Check |
|---|---|
| MySQL connection refused | Confirm MySQL is running and `DB_URL` host/port/database match the actual server. |
| Access denied for MySQL | Verify `DB_USER`/`DB_PASSWORD`; ensure the user can access `food_delivery_db`. |
| Missing table/column | For an existing database, apply the missing additive migration; do not rerun `schema.sql`. |
| Tomcat shows 404 for the app | Check that the context deployed successfully, inspect Catalina logs, and use the actual context path (`/JAVAfinal` in the current SmartTomcat setup, or `/OnlineFoodDelivery` for the named WAR). |
| `NoClassDefFoundError` during deployment | Rebuild with `mvn clean package` and redeploy the WAR or restart SmartTomcat so it loads current classes. |
| Maven command not found | Install Maven 3.x and add its `bin` directory to `PATH`, or use the IDE's Maven integration. |
| Delivery quote says services are not configured | Set both `OSM_GEOCODING_URL` and `OSM_ROUTING_URL` in the Tomcat process environment or project-root `.env`, then restart Tomcat. |
| Address not found | Enter a specific Kathmandu-area address or select a map pin; address lookup is not autocomplete. |
| No route or location is outside the radius | Choose another location inside the configured Kathmandu service area; OSRM road distance, not straight-line distance, is checked. |
| Map tiles do not appear | Check browser network access to Leaflet CDN and OpenStreetMap tiles; try manual address lookup if tiles alone are unavailable. |
| Login redirects unexpectedly | Confirm the customer session is active and that the deployment context path matches generated links. |
| AI assistant unavailable | Check `GEMINI_API_KEY`, model names, server egress, and Gemini quota; checkout does not depend on AI. |

## Tests and verification

Run the automated suite with `mvn clean test`. Existing tests cover delivery-fee calculations, coordinate-aware quote/radius behavior, and post-login redirect validation. The project does not currently have automated integration coverage for the full MySQL order-placement flow or real browser geolocation permissions.

### Delivery distance calculation test cases

These results describe the current implementation; “Not yet executed” means the behavior is present or inspectable in code, but this test case has not been run as a dedicated test.

| ID | Test case | Result based on current code | Status |
|---|---|---|---|
| D1 | Valid delivery location | The backend geocodes the address, requests a driving route, and returns the distance and calculated fee for checkout to display. | Passed in a manual checkout quote check. |
| D2 | Invalid address | If geocoding returns no match, the customer sees “We could not find this delivery address in Nepal. Check the address and try again.” An out-of-bounds location instead shows “Choose a delivery location within the Kathmandu service area.” Neither produces a quote or order. | Not yet executed; the message for an unresolved text address differs from the proposed expected message. |
| D3 | Successful geocoding | A valid address is converted to coordinates; the quote response includes latitude and longitude. | Passed in a manual checkout quote check. |
| D4 | Geocoding or routing service unavailable | The quote request reports an error (HTTP 503 for provider/service-unavailable failures); checkout clears the prior quote and blocks order placement. The current code does **not** apply a fixed NPR 150 fee and does not allow an order without a successful route. | Not met: the proposed NPR 150 fallback is not implemented. |
| D5 | Location outside the Kathmandu service area | Coordinates outside the configured bounds (latitude 27.55–27.80, longitude 85.20–85.50) are rejected with “Choose a delivery location within the Kathmandu service area.” No fee is quoted. The maximum road-distance limit is checked separately. | Not yet executed as a dedicated bounds test. |
| D6 | Correct distance and charge | The fee is `max(minimum fee, base fee + road distance in km × per-km rate)`, rounded to two decimals. For NPR 20 base + 5 km × NPR 15/km, the result is NPR 95. | Passed by automated fee tests; the 5.197 km quote also returned NPR 97.96 in a manual check. |
| D7 | Customer changes the map location | Selecting a different map location requests a new backend quote, updating the distance and charge before checkout. | Passed in a manual map-selection/quote-refresh check. |

**D4 requirement gap:** The current failure behavior intentionally avoids inventing a delivery charge. To meet the NPR 150 expectation, a fixed fallback must be added to the backend and the rules for when it applies must be defined; until then, D4 must not be reported as passed.

### AI chatbot test cases

The AI tests below have not been run as a dedicated test suite. Live successful-response testing requires a valid `GEMINI_API_KEY`.

| ID | Test case | Result based on current code | Status |
|---|---|---|---|
| C1 | Successful message submission | A non-empty message is posted to `/chat`, where the servlet processes it and returns JSON. | Not yet executed. |
| C2 | Successful AI response | With a valid API key and a successful Gemini response, the server returns the generated text and the page displays it. | Not yet executed; requires a live Gemini service/API key. |
| C3 | Empty message | The page's `sendMessage` function silently returns for blank input, so it does not show the customer an explanation. A direct empty request to `/chat` returns “Please enter a message.” | Not met in the UI: the customer is not informed when submitting an empty message. |
| C4 | AI service unavailable | Server-side failures are returned as an error response; network failures show “The AI service is temporarily unavailable” with a retry button. These errors are confined to the chat interaction and do not stop the rest of the application. | Implemented; not yet tested against a simulated/live outage. |
| C5 | Invalid or unexpected response | Missing/empty Gemini response content is handled as an error; invalid JSON or unexpected response data is caught by the page and shown as an unavailable message instead of breaking the page. | Implemented; not yet executed as a dedicated test. |
