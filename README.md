# Shop Easy – Flutter E-Commerce Application

Shop Easy is a Flutter shopping application built for the NextENT assignment. It lets users browse products, search and filter by category, manage a shopping cart, place an order using Cash on Delivery or simulated UPI, and view their order history.

---

## 1. Project Overview

Shop Easy is a client-side e-commerce app written in Dart using Flutter and Material 3. The app is designed to demonstrate a complete five-screen shopping flow without relying on a backend server.

Users start on the store home screen, add items to their cart, review quantities and delivery charges, choose a payment method at checkout, see an order confirmation with a generated Order ID, and check past orders in the **My Orders** tab. All product data and images are bundled inside the project, and cart and order records are saved locally on the device.

---

## 2. Main Features

- **Home and Product Listing (`My Store`):** Displays 10 products in a two-column grid with local product images, product names, and prices in Indian Rupees (`₹`).
- **Search and Category Filtering:** Users can type in the `Search products...` bar to filter products by name and tap horizontal category chips (`All`, `Electronics`, `Fashion`, `Home`, `Accessories`, `Beauty`) to narrow down the list.
- **Add to Cart:** Each product card has an **Add to Cart** button that adds the item to the cart, updates the cart count badge in the top bar, and shows a short confirmation message.
- **Shopping Cart (`My Cart`):** Displays added items with thumbnails, unit prices, individual item subtotals, `+` and `-` quantity buttons, and a delete icon to remove an item. Reducing quantity to zero removes the item automatically.
- **Delivery Fee and Total Calculation:** Orders under `₹1000` include a `₹49.00` delivery fee; orders of `₹1000` or more qualify for `FREE` delivery.
- **Checkout (`Checkout`):** Shows an itemized order summary and lets the user choose between **Cash on Delivery** (default) and **UPI Payment** (simulated demo mode). Duplicate order submissions are blocked while an order is being saved.
- **Order Confirmation (`Order Success`):** Displays `Order Placed Successfully!`, the generated Order ID (`SE<timestamp>`), ordered items and quantities, payment method, status (`Placed`), and total amount.
- **Order History (`My Orders`):** Lists previously placed orders newest-first with status badges (`Placed`, `Processing`, `Delivered`). Tapping an order opens an **Order Details** bottom sheet showing each item's unit price and line total.
- **Local Persistence:** Cart items and placed orders are saved locally and remain available after restarting the app.

---

## 3. Technologies Used

| Technology / Package | Version / Constraint | Purpose |
| :--- | :--- | :--- |
| **Flutter** | Stable (`3.50.1` tested) | UI toolkit used to build all screens and navigation. |
| **Dart** | `^3.14.0` | Programming language for models, state management, and widgets. |
| **`material_ui`** | `^1.1.0` | Provides Material 3 UI components (`NavigationBar`, `Badge`, `ChoiceChip`, `FilledButton`, `RadioGroup`). |
| **`ChangeNotifier` + `AnimatedBuilder`** | Built into Flutter | Updates the UI automatically when cart items or orders change. |
| **`shared_preferences`** | `^2.5.6` | Stores cart and order data locally on the device as JSON strings. |
| **`cupertino_icons`** | `^1.0.8` | Default icon dependency declared in `pubspec.yaml`. |
| **`flutter_test` & `flutter_lints`** | SDK / `^6.0.0` | Used for widget/integration tests and static code checks. |

No backend API, external database, or live payment gateway is used.

---

## 4. Project Folder Structure

```text
shop_easy_v2/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts              # Android build settings (applicationId: com.example.shop_easy)
│   │   └── src/main/AndroidManifest.xml  # Android permissions and launcher activity
│   ├── build.gradle.kts
│   └── settings.gradle.kts
├── assets/
│   └── images/
│       └── products/                     # Local product images bundled with the app
│           ├── backpack.jpg
│           ├── coffee_mug.png
│           ├── cotton_tshirt.jpg
│           ├── face_serum.jpg
│           ├── headphones.jpg
│           ├── moisturizer.jpg
│           ├── running_shoes.jpg
│           ├── smart_watch.jpg
│           ├── sunglasses.jpg
│           └── table_lamp.jpg
├── lib/
│   ├── models/                           # Empty directory (Product class is in lib/main.dart)
│   ├── screens/                          # Empty directory (all 5 screens are in lib/main.dart)
│   ├── services/                         # Empty directory
│   ├── utils/                            # Empty directory
│   ├── widgets/                          # Empty directory (reusable widgets are in lib/main.dart)
│   └── main.dart                         # App entry point, product data, ShopState, and all screens
├── test/
│   └── widget_test.dart                  # Widget and end-to-end tests
├── analysis_options.yaml                 # Lint rules (flutter_lints)
├── pubspec.yaml                          # Dependencies and asset folder configuration
└── README.md                             # Project documentation
```

All active Dart code (`Product`, `ShopState`, `ShopEasyApp`, `HomeShell`, `HomeScreen`, `ProductCard`, `CartScreen`, `TotalPanel`, `CheckoutScreen`, `SuccessScreen`, `OrdersScreen`, and `EmptyView`) is located in `lib/main.dart`.

---

## 5. Application Working

1. **App Startup:** `main()` in `lib/main.dart` initializes `SharedPreferences`, creates a `ShopState` instance, calls `await state.load()` to read any saved cart and orders from local storage, and launches `ShopEasyApp`.
2. **Home Screen Display:** `HomeShell` opens on tab 0 (`HomeScreen`). `HomeScreen` reads the constant `products` list and displays matching items in a two-column `GridView.builder` using `ProductCard`.
3. **Filtering and Selecting Products:** Typing in the search bar updates `_searchQuery`, and tapping a category chip updates `_selectedCategory`. Both filters run together to show matching products.
4. **Adding to Cart:** Tapping **Add to Cart** calls `state.add(product)`, which increases that product's count in the `cart` map, saves the cart to `SharedPreferences`, and calls `notifyListeners()`. The cart badge in `HomeScreen` listens via `AnimatedBuilder` and updates right away.
5. **Managing the Cart:** Tapping the cart icon opens `CartScreen`. `CartScreen` displays `cartProducts`, calculates each line total via `state.itemSubtotal(p)`, and lets the user adjust quantities (`state.add`, `state.minus`) or remove items (`state.remove`). `TotalPanel` reads `state.subtotal`, `state.deliveryFee`, and `state.total` from `ShopState`.
6. **Checkout:** Tapping **Proceed to Checkout** opens `CheckoutScreen`, which reads the same `ShopState` totals and displays the selected products.
7. **Payment and Order Creation:** The user picks **Cash on Delivery** or **UPI Payment** and taps **Confirm Order**. `CheckoutScreen` checks that the cart is not empty and prevents double-taps using a `busy` flag, then calls `state.checkout(payment)`.
8. **Saving the Order:** `ShopState.checkout()` creates a new order map with a unique ID (`SE<millisecondsSinceEpoch>`), a copy of the ordered items (`name`, `price`, `quantity`), totals, payment method, status (`Placed`), and timestamp. It saves the updated `orders` list to `SharedPreferences`, clears the cart, saves the empty cart, and notifies listeners.
9. **Order Confirmation:** `CheckoutScreen` navigates via `Navigator.pushReplacement` to `SuccessScreen`, passing the newly created `order` map to display the Order ID and summary.
10. **Viewing Past Orders:** Tapping **View My Orders** on `SuccessScreen` (or switching to the **My Orders** tab in `HomeShell`) opens `OrdersScreen`, which reads `state.orders`, sorts them newest-first, and opens an **Order Details** bottom sheet when an order card is tapped.

---

## 6. Requirements

- **Flutter SDK:** Stable channel (tested with Flutter `3.50.1`)
- **Dart SDK:** `^3.14.0` (as specified in `pubspec.yaml`; tested with Dart `3.14.0`)
- **Code Editor / IDE:** Visual Studio Code or Android Studio with Flutter/Dart plugins
- **Target Platform Tools:**
  - **Google Chrome** for running the web preview
  - **Android Studio / Android SDK** for running on an Android emulator or building an Android APK
  - **Visual Studio (Desktop development with C++)** only if you want to run the app natively on Windows desktop

---

## 7. Installation and Setup

**Step 1: Clone the repository**

Replace `YOUR_GITHUB_REPOSITORY_URL` with your actual GitHub repository URL:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

**Step 2: Open the project folder**

```bash
cd shop_easy_v2
```

**Step 3: Install dependencies**

```bash
flutter pub get
```

**Step 4: Check available devices**

```bash
flutter devices
```

---

## 8. How to Run the Application

- **Run in Google Chrome:**

  ```bash
  flutter run -d chrome
  ```

  Chrome is available on Windows for live testing. You can open Chrome DevTools (`F12`) and toggle the mobile device toolbar (`Ctrl+Shift+M`) to preview a phone-sized screen.

- **Run on Windows Desktop:**

  ```bash
  flutter run -d windows
  ```

  Running on Windows desktop requires **Visual Studio** with the **Desktop development with C++** workload installed. On machines without Visual Studio installed, use Chrome instead.

- **Run on Android Emulator:**

  Start an Android emulator from Android Studio (or connect an Android device), verify it appears in `flutter devices`, and run:

  ```bash
  flutter run
  ```

---

## 9. How to Build the Application

To build a release Android APK:

```bash
flutter build apk --release
```

After the build finishes, the generated APK file is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Building the Android APK requires the Android SDK and Java toolchain (configured in `android/app/build.gradle.kts` with Java 17).

---

## 10. Screens and User Interface

1. **Home / Product Listing (`HomeScreen`):** Shows the `My Store` AppBar with a cart badge, a search bar, horizontal category chips, and a two-column product grid. Users can search, filter by category, add items to the cart, and open the cart.
2. **Shopping Cart (`CartScreen`):** Lists selected products with images, quantity controls (`+` / `-`), remove buttons, and a bottom summary panel (`TotalPanel`) showing subtotal, delivery fee, total, and **Proceed to Checkout**. When empty, it shows a **Continue Shopping** button.
3. **Checkout (`CheckoutScreen`):** Displays the order summary, delivery fee, payable total, and radio buttons for **Cash on Delivery** and simulated **UPI Payment**, along with a **Confirm Order** button.
4. **Order Success (`SuccessScreen`):** Confirms the placed order with a checkmark icon, `Order Placed Successfully!`, the Order ID, item list, payment method, status, and **View My Orders** / **Continue Shopping** buttons.
5. **My Orders (`OrdersScreen`):** Displays saved order cards with Order ID, items summary, payment method, status chip, and total. Tapping a card opens an **Order Details** bottom sheet. When no orders exist, it shows `No orders yet` and a **Continue Shopping** button.

---

## 11. Data and Storage

- **Product Information:** Stored statically in `lib/main.dart` as a `const List<Product>` (`products`), with product images loaded locally from `assets/images/products/`.
- **Cart Storage:** Maintained in memory inside `ShopState.cart` (`Map<String, int>`) and persisted locally in `SharedPreferences` under the `'cart'` key as JSON.
- **Order Storage:** Maintained in memory inside `ShopState.orders` (`List<Map<String, dynamic>>`) and persisted locally in `SharedPreferences` under the `'orders'` key as JSON. Each saved order keeps its own item names, prices, and quantities independently of the cart.
- **Backend / API:** Not used. All data stays on the local device (or browser `localStorage` when running in Chrome).

---

## 12. Testing and Verification

You can verify static analysis and automated tests with:

```bash
flutter analyze
flutter test
```

- **`flutter analyze`:** Checks the codebase against `analysis_options.yaml` (`No issues found!` confirmed).
- **`flutter test`:** Runs the 9 widget and integration tests in `test/widget_test.dart` (`9/9` passed), covering home search and categories, cart quantity updates and removal, delivery fee and total math, checkout COD and simulated UPI, duplicate-tap prevention, order success navigation, order details sheet, empty states, and persistence across app restarts.
- **Live Run:** `flutter run -d chrome` launched and ran cleanly. Native Windows desktop (`flutter run -d windows`) was not runnable on the test machine because Visual Studio C++ desktop tools were not installed, and no physical Android device or emulator was attached during testing (though `flutter build apk --release` built `app-release.apk` successfully).

---

## 13. Limitations and Future Improvements

**Current Limitations:**

- Product data is hardcoded locally rather than loaded from a server.
- UPI payment is simulated for demonstration only; no real payment transaction takes place.
- There is no user login, shipping address form, or automatic order status progression.
- All Dart source code is kept in `lib/main.dart` while the `lib/models/`, `lib/screens/`, `lib/services/`, `lib/utils/`, and `lib/widgets/` folders are empty.

**Future Improvements (Not Currently Implemented):**

- Connect to a backend API or database for dynamic products and order sync.
- Add user authentication and saved delivery addresses.
- Integrate a live payment gateway.
- Add real-time order tracking updates.
- Split `lib/main.dart` into separate files inside the existing `lib/` subfolders.

---

## 14. Conclusion

Shop Easy demonstrates how a multi-screen e-commerce flow—product browsing, search and category filtering, cart management, checkout, order confirmation, and persisted order history—can be built cleanly in Flutter using `ChangeNotifier`, Material 3 widgets, local assets, and `shared_preferences`.

---

## Project Details

- **Project Name:** Shop Easy
- **Internship:** NextENT
- **Author:** `<Villuri anjali>
- **GitHub Repository:** <https://github.com/anjalivilluri/shop_easy_flutter>
