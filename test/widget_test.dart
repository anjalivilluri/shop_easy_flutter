import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_easy/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('My Store home screen supports search, categories, cart & nav', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = ShopState(prefs);
    await state.load();

    await tester.pumpWidget(ShopEasyApp(state: state));
    await tester.pump();

    expect(find.text('My Store'), findsOneWidget);
    expect(find.text('Headphones'), findsOneWidget);

    // Filter by category (scroll horizontally to 'Beauty' first)
    await tester.ensureVisible(find.text('Beauty'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beauty'));
    await tester.pump();
    expect(find.text('Face Serum'), findsOneWidget);
    expect(find.text('Headphones'), findsNothing);

    // Empty state when search has no match
    await tester.enterText(find.byType(TextField), 'NonExistentItem');
    await tester.pump();
    expect(find.text('No products found matching your filter'), findsOneWidget);

    // Combine category + search
    await tester.ensureVisible(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Watch');
    await tester.pump();
    expect(find.text('Smart Watch'), findsOneWidget);
    expect(find.text('Headphones'), findsNothing);

    // Add to Cart updates badge and shows SnackBar
    await tester.ensureVisible(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to Cart'));
    await tester.pump();
    expect(state.count, 1);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Smart Watch added to cart'), findsOneWidget);
  });

  testWidgets('Empty Cart navigates back to Home via Continue Shopping', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = ShopState(prefs);
    await state.load();

    await tester.pumpWidget(ShopEasyApp(state: state));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();

    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Continue Shopping'), findsOneWidget);

    await tester.tap(find.text('Continue Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('My Store'), findsOneWidget);
  });

  testWidgets(
    'CartScreen supports quantity changes, removal, totals & checkout nav',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();

      await tester.pumpWidget(ShopEasyApp(state: state));
      await tester.pump();

      // Add Coffee Mug (₹299) from Home
      await tester.enterText(find.byType(TextField), 'Coffee Mug');
      await tester.pump();
      await tester.ensureVisible(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart'));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      // Navigate to My Cart
      await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
      await tester.pumpAndSettle();
      expect(find.text('My Cart'), findsOneWidget);
      expect(find.text('Coffee Mug'), findsOneWidget);
      expect(find.text('Subtotal (1 item)'), findsOneWidget);
      expect(find.text('₹49.00'), findsOneWidget); // Delivery fee < 1000
      expect(find.text('₹348.00'), findsOneWidget); // 299 + 49

      // Increase quantity (+)
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(state.count, 2);
      expect(find.text('Subtotal (2 items)'), findsOneWidget);
      expect(find.text('₹598.00'), findsWidgets);
      expect(find.text('₹647.00'), findsOneWidget); // 598 + 49

      // Decrease quantity (-)
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump();
      expect(state.count, 1);
      expect(find.text('₹348.00'), findsOneWidget);

      // Remove via delete icon shows SnackBar and empty state
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect(state.count, 0);
      expect(find.text('Coffee Mug removed from cart'), findsOneWidget);
      expect(find.text('Your cart is empty'), findsOneWidget);

      // Go back, add Headphones (₹1499 -> FREE delivery), proceed to Checkout
      await tester.tap(find.text('Continue Shopping'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Headphones');
      await tester.pump();
      await tester.ensureVisible(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(
        tester.element(find.byType(CartScreen)),
      ).clearSnackBars();
      await tester.pumpAndSettle();
      expect(find.text('FREE'), findsOneWidget);
      expect(find.text('₹1499.00'), findsWidgets);

      await tester.tap(
        find.widgetWithText(FilledButton, 'Proceed to Checkout'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Checkout'), findsOneWidget);
    },
  );

  testWidgets(
    'CheckoutScreen displays summary, payment options, places order & clears cart',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();
      await state.add(products.first); // Headphones ₹1499
      await state.add(products.last); // Moisturizer ₹499

      await tester.pumpWidget(
        MaterialApp(home: CheckoutScreen(state: state)),
      );
      await tester.pump();

      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Headphones'), findsOneWidget);
      expect(find.text('Moisturizer'), findsOneWidget);
      expect(find.text('Subtotal (2 items)'), findsOneWidget);
      expect(find.text('FREE'), findsOneWidget);
      expect(find.text('₹1998.00'), findsWidgets);

      // Select UPI Payment
      await tester.ensureVisible(find.text('UPI Payment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UPI Payment'));
      await tester.pump();
      expect(
        find.textContaining('Simulated UPI selected'),
        findsOneWidget,
      );

      // Confirm Order
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(state.count, 0);
      expect(state.orders.length, 1);
      expect(state.orders.first['status'], 'Placed');
      expect(state.orders.first['payment'], 'UPI (Simulated)');
      expect(
        (state.orders.first['id'] as String).startsWith('SE'),
        isTrue,
      );
      expect(find.text('${state.orders.first['id']}'), findsOneWidget);
      expect(find.text('Headphones × 1'), findsOneWidget);
      expect(find.text('Moisturizer × 1'), findsOneWidget);
      expect(find.text('UPI (Simulated)'), findsOneWidget);
      expect(find.text('Placed'), findsOneWidget);
      expect(find.text('₹1998.00'), findsOneWidget);

      // Navigate to View My Orders
      await tester.ensureVisible(find.text('View My Orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View My Orders'));
      await tester.pumpAndSettle();
      expect(find.text('My Orders'), findsWidgets);
    },
  );

  testWidgets('SuccessScreen Continue Shopping navigates to Home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = ShopState(prefs);
    await state.load();
    await state.add(products.first);
    final order = await state.checkout('Cash on Delivery');

    await tester.pumpWidget(
      MaterialApp(
        home: SuccessScreen(state: state, order: order),
      ),
    );
    await tester.pump();

    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.text('${order['id']}'), findsOneWidget);
    expect(find.text('Cash on Delivery'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue Shopping'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue Shopping'));
    await tester.pumpAndSettle();

    expect(find.text('My Store'), findsOneWidget);
    expect(state.orders.length, 1);
  });

  testWidgets('CheckoutScreen handles empty cart safely', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = ShopState(prefs);
    await state.load();

    await tester.pumpWidget(MaterialApp(home: CheckoutScreen(state: state)));
    await tester.pump();

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
    expect(find.textContaining('Confirm Order'), findsNothing);
  });

  testWidgets('OrdersScreen empty state navigates to Home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = ShopState(prefs);
    await state.load();

    await tester.pumpWidget(MaterialApp(home: OrdersScreen(state: state)));
    await tester.pump();

    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.text('Continue Shopping'), findsOneWidget);

    await tester.tap(find.text('Continue Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('My Store'), findsOneWidget);
  });

  testWidgets(
    'OrdersScreen displays persisted orders & opens Order Details sheet',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();

      await state.add(products.first); // Headphones ₹1499
      final order = await state.checkout('Cash on Delivery');

      // Simulate app restart by creating a new ShopState from SharedPreferences
      final restartedState = ShopState(prefs);
      await restartedState.load();

      await tester.pumpWidget(
        MaterialApp(home: OrdersScreen(state: restartedState)),
      );
      await tester.pump();

      expect(find.text('Order ${order['id']}'), findsOneWidget);
      expect(find.text('Headphones × 1'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);
      expect(find.text('Placed'), findsOneWidget);
      expect(find.text('₹1499.00'), findsOneWidget);

      // Tap order card to open Order Details
      await tester.tap(find.text('Order ${order['id']}'));
      await tester.pumpAndSettle();

      expect(find.text('Order Details'), findsOneWidget);
      expect(find.text('Order ID: ${order['id']}'), findsOneWidget);
      expect(find.text('₹1499 × 1'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Order Details'), findsNothing);
    },
  );

  testWidgets(
    'End-to-end flow: Home -> Cart -> Checkout (COD) -> Success -> My Orders -> Restart persistence',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();

      await tester.pumpWidget(ShopEasyApp(state: state));
      await tester.pump();

      // 1. HOME: Category + Search + Add to Cart + Badge
      await tester.tap(find.text('Accessories'));
      await tester.pump();
      expect(find.text('Backpack'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Backpack');
      await tester.pump();
      await tester.ensureVisible(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart'));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      // Clear snackbar and navigate to Cart
      ScaffoldMessenger.of(
        tester.element(find.byType(HomeScreen)),
      ).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
      await tester.pumpAndSettle();

      // 2. SHOPPING CART: Increase quantity (Backpack ₹999 x 2 = ₹1998 -> FREE delivery)
      expect(find.text('My Cart'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(state.count, 2);
      expect(find.text('FREE'), findsOneWidget);
      expect(find.text('₹1998.00'), findsWidgets);

      // Proceed to Checkout
      await tester.tap(
        find.widgetWithText(FilledButton, 'Proceed to Checkout'),
      );
      await tester.pumpAndSettle();

      // 3. CHECKOUT: COD default, tap Confirm Order twice rapidly to verify duplicate prevention
      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Backpack'), findsOneWidget);
      expect(find.text('₹999 × 2'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      await tester.pumpAndSettle();

      // 4. ORDER SUCCESS: Verify single order, ID, items, total, payment, status
      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(state.orders.length, 1);
      expect(state.count, 0);
      final orderId = state.orders.first['id'] as String;
      expect(find.text(orderId), findsOneWidget);
      expect(find.text('Backpack × 2'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);
      expect(find.text('Placed'), findsOneWidget);
      expect(find.text('₹1998.00'), findsNWidgets(2));

      // Navigate to My Orders
      await tester.ensureVisible(find.text('View My Orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View My Orders'));
      await tester.pumpAndSettle();

      // 5. MY ORDERS: Verify order appears & details open
      expect(find.text('Order $orderId'), findsOneWidget);
      await tester.tap(find.text('Order $orderId'));
      await tester.pumpAndSettle();
      expect(find.text('Order Details'), findsOneWidget);
      expect(find.text('₹999 × 2'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // 6. PERSISTENCE: Close app & reopen with fresh ShopState from SharedPreferences
      final restartedState = ShopState(prefs);
      await restartedState.load();
      await tester.pumpWidget(
        ShopEasyApp(key: UniqueKey(), state: restartedState),
      );
      await tester.pump();

      // Switch to My Orders tab in NavigationBar
      await tester.tap(find.text('My Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Order $orderId'), findsOneWidget);
      expect(find.text('Backpack × 2'), findsOneWidget);
      expect(find.text('₹1998.00'), findsOneWidget);
    },
  );
}
