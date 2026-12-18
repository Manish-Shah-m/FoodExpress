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
3. Open **Import** and choose `sql/migration_customer_ai.sql`, or open **SQL** and paste the file contents.
4. Click **Go**.
5. Confirm that the `users` table and the `ingredients`, `dietary_classification`, `spice_level`, `available`, and `customizations` columns were created without deleting existing records.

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
