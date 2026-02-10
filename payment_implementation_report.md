# Payment Implementation Report

**Key ID:** `[HIDDEN_IN_ENV]` (See `.env.dev`)  
**Description:** Used for testing payments in the development environment.
**Location:** Found in `.env.dev` file.

---

## 2. Overview of Payment Architecture
The application supports three primary payment methods:
1.  **Store Wallet**: Users can pay using their in-app wallet balance. If the balance is insufficient, they can top it up via Razorpay.
2.  **Pay Online**: Direct payment using Razorpay (Credit/Debit Card, UPI, Netbanking).
3.  **Cash On Delivery (COD)**: Orders acts as a reservation, confirmed via OTP sent to email.

### Key Files & Roles
| File Path | Role |
| :--- | :--- |
| `lib/screens/payment/checkoutscreen.dart` | Main UI for selecting payment method and initiating the "Proceed to Buy" action. |
| `lib/widgets/add_money_wallet.dart` | Handles the "Add Money" popup logic using Razorpay to top up the wallet. |
| `lib/controllers/payment_controller.dart` | Contains core business logic: order creation, stock updates, and database interactions. |
| `.env.dev` | Stores sensitive configuration like the Razorpay API Key. |

---

## 3. Detailed Payment Flows

### A. Flow: "Pay Online" (Direct Payment)
1.  **User Action**: Parent screen `CheckoutScreen` displays payment options. User selects **"Pay Online"**.
2.  **Initiation**:
    -   When the user clicks "Proceed to Buy" in `ProceedToBuySection2` (inside `checkoutscreen.dart`), the app checks for valid user details and shipping address.
    -   It calls `_openCheckout(amount)` with the total cart value.
3.  **Razorpay Interaction**:
    -   The app initializes the `Razorpay` instance.
    -   It retrieves the key (`rzp_test_...`) from `.env.dev`.
    -   It calls `_razorpay.open(options)` with:
        -   `key`: The API Key.
        -   `amount`: Amount in paise (multiply by 100).
        -   `name`: "Cluck And Egg Wallet" (as configured).
        -   `description`: Payment description.
4.  **Completion**:
    -   **Success**: The `_handlePaymentSuccess` listener is triggered.
        -   A processing dialog appears.
        -   `paymentController.placeOrder` is called to create the order in Firestore.
        -   User is navigated to `PaymentSuccessScreen`.
    -   **Failure**: The `_handlePaymentError` listener logs the error and shows a message.

### B. Flow: "Store Wallet" Payment
1.  **User Action**: User selects **"Store Wallet"** in `CheckoutScreen`.
2.  **Validation**:
    -   The app checks the user's wallet balance from the `wallets` collection in Firestore.
    -   If the balance is **insufficient**, the user is prompted to "Add Money" (see Flow C).
    -   If valid, the user proceeds to click "Proceed to Buy".
3.  **Processing**:
    -   The app runs a Firestore Transaction:
        -   Locks the wallet document.
        -   Deducts the order total from the current balance.
        -   Updates the `balance` field.
4.  **Order Creation**:
    -   After successful deduction, `paymentController.placeOrder` is called.
    -   User is navigated to `PaymentSuccessScreen`.

### C. Flow: Wallet Top-Up (Add Money)
1.  **User Action**: User clicks "Add Money" (available in `CheckoutScreen` if balance is low).
2.  **UI**: `AddMoneyPopup2` (`add_money_wallet.dart`) opens.
3.  **Initiation**: User enters amount (min ₹500) and clicks "Continue".
4.  **Razorpay Interaction**:
    -   Similar to Flow A, `razorpay.open` is called with the entered amount.
5.  **Completion**:
    -   **Success**: `_handlePaymentSuccess` is triggered.
    -   **Database Update**:
        -   The app updates the user's document in the `wallets` collection.
        -   It increments the `balance`.
        -   It adds a new transaction record to the `transactions` array with `type: 'add'` and `method: 'Razorpay'`.
    -   **Feedback**: A snackbar confirms "Wallet Updated Successfully".

### D. Flow: Cash On Delivery (COD)
1.  **User Action**: User selects **"Cash On Delivery"** (if enabled).
2.  **Verification**:
    -   The app generates a numeric OTP (`paymentController.generateOTP`).
    -   It sends this OTP to the user's registered email via `EmailJS` integration (`paymentController.sendOtpToEmail`).
3.  **Confirmation**:
    -   User enters the OTP in `OtpScreen`.
    -   Upon verification, `placeOrder` is called.

---

## 4. Backend & Database Logic (`payment_controller.dart`)

When `placeOrder` is called (regardless of payment method), the following happens:

1.  **Order ID Generation**: A unique, incremental Order ID (e.g., `ORD1000000001`) is generated.
2.  **Main Order Entry**:
    -   A new document is created in `p_orders` collection.
    -   Contains user info, address, total price, status (default: 'Order Received'), and payment type.
3.  **Transaction Entry**:
    -   A record is added to `p_transactions`.
4.  **Order Items**:
    -   For each item in the cart, a document is created in `p_order_items`.
    -   Unique Item IDs (starting with `ITM...`) are generated.
    -   Delivery dates/times are calculated based on `delivery_schedules` collection rules.
    -   **Stock Management**: `updateProductStock` is called to decrement inventory in `T_products` (and `T_stocks`).
5.  **Cleanup**:
    -   The user's cart (`cart` collection) is cleared.
    -   Local cart state is reset.
    -   Admin notification is sent (via FCM).

## 5. Summary of Key Database Collections Involved
*   `p_orders`: Stores the main order details.
*   `p_order_items`: Stores individual items for each order.
*   `p_transactions`: Logs financial transactions associated with orders.
*   `wallets`: Stores user wallet balance and transaction history.
*   `users`: User profile information.
*   `address`: User shipping addresses.
*   `T_products` / `T_stocks`: Inventory management.
*   `delivery_schedules`: Rules for determining delivery slots.

---

## 6. Gullak (Digital Gold & Silver) Payment Flow

 **File:** `lib/screens/gullak/checkout_screen.dart`

This module handles payments for Digital Gold and Silver (both SIP and One-Time purchases).

### Workflow
1.  **Selection**: User selects metal type, weight/amount, and frequency in `DigitalGoldDetailsScreen` or `SilverDetailsScreen`.
2.  **Checkout Initialization**:
    -   Navigates to `CheckoutScreen` with parameters (`amount`, `metalType`, `frequency`, `weight`).
    -   `Razorpay` instance is initialized in `initState`.
3.  **Payment Trigger**:
    -   User clicks **"Pay"** (or "Autosave").
    -   `_openCheckout()` is called.
    -   Uses `ROZORPAY_KEY` from `.env` (or fallback test key).
    -   Opens Razorpay standard checkout.
4.  **Success Handler (`_handlePaymentSuccess`)**:
    -   **Record Transaction**: Adds a document to `gullak_orders` collection with status 'success'.
    -   **Update Portfolio**:
        -   Updates `gullak_portfolio` collection for the user.
        -   Increments `gold_balance_gm` or `silver_balance_gm` based on the purchased weight.
        -   Uses a Firestore Transaction to ensure data integrity.
    -   **Feedback**: Shows a success Snackbar and navigates user back to Gullak Home.
5.  **Error Handling**:
    -   Logs errors and displays a red Snackbar if payment fails or external wallet is selected.

### Database Collections (Gullak Specific)
*   **`gullak_orders`**: Stores purchase history for gold/silver.
    *   Fields: `userId`, `amount`, `metalType`, `weight`, `frequency`, `type` (Buy/SIP), `paymentId`, `orderId`, `signature`, `status`, `createdAt`.
*   **`gullak_portfolio`**: Stores current holdings.
    *   Document ID: `userId`
    *   Fields: `gold_balance_gm` (number), `silver_balance_gm` (number), `updatedAt`.

