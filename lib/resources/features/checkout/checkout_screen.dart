import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/providers/addresses_provider.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/shipping_provider.dart';
import '../../core/widgets/checkout_address_selector.dart';
import '../../core/widgets/promo_code_widget.dart';
import '../../core/widgets/shipping_selector_widget.dart';
import '../../core/providers/coupon_provider.dart';

// --- NEW IMPORT: Order Provider for Placement Logic ---
import '../../core/providers/order_provider.dart';

import 'checkout_payment_selector.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  /// Flipped by the first Place Order attempt. Until then the page stays quiet;
  /// afterwards a missing section reports itself and clears the moment it's
  /// filled in, because the message is derived from provider state rather than
  /// stored.
  bool _validated = false;

  final _scrollController = ScrollController();
  final _addressSectionKey = GlobalKey();
  final _shippingSectionKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollTo(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) return;
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    // Watch all the selected states
    final selectedAddress = ref.watch(selectedCheckoutAddressProvider);
    final selectedShipping = ref.watch(selectedShippingProvider);
    final appliedCoupon = ref.watch(appliedCouponProvider);

    // Math Calculations
    final cartItems = ref.watch(cartProvider);
    final cartSubtotal = cartItems.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
    final shippingCost = selectedShipping?.baseCost ?? 0.0;
    final discountAmount = appliedCoupon?.calculateDiscountAmount(cartSubtotal) ?? 0.0;

    // Final Total (Subtotal + Shipping - Discount)
    final finalTotal = (cartSubtotal + shippingCost) - discountAmount;

    final addressMissing = _validated && selectedAddress == null;
    final shippingMissing = _validated && selectedShipping == null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n?.checkout ?? 'Checkout',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Delivery Address Section 📍
            Container(key: _addressSectionKey, child: const CheckoutAddressSelector()),
            // Reported here rather than in a SnackBar: on a page this long the
            // toast appeared nowhere near the section it was about.
            if (addressMissing)
              _SectionError(message: l10n?.checkoutSelectAddress ?? 'Choose a delivery address'),

            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 24),

            // 2. Shipping Methods Section 🚚
            Container(key: _shippingSectionKey, child: const ShippingSelectorWidget()),
            if (shippingMissing)
              _SectionError(message: l10n?.checkoutSelectShipping ?? 'Choose a shipping method'),

            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 24),

            // 3. Payment Methods Section 💳
            const CheckoutPaymentSelector(),

            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 24),

            // 4. Promo Code Section 🎟️
            const PromoCodeWidget(),

            const SizedBox(height: 32),

            // 5. Order Summary Section 🧾
            Text(
              l10n?.checkoutOrderSummary ?? 'Order Summary',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  // Subtotal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.checkoutSubtotal ?? 'Subtotal',
                        style: TextStyle(color: theme.hintColor, fontSize: 15),
                      ),
                      Text('\$${cartSubtotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Dynamic Discount Row
                  if (discountAmount > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n?.checkoutDiscount ?? 'Discount',
                          style: const TextStyle(color: Colors.green, fontSize: 15),
                        ),
                        Text(
                          '-\$${discountAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 15),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Shipping Cost
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.checkoutShippingFee ?? 'Shipping Fee',
                        style: TextStyle(color: theme.hintColor, fontSize: 15),
                      ),
                      Text(
                        shippingCost == 0.0 ? (l10n?.checkoutFree ?? 'Free') : '\$${shippingCost.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: shippingCost == 0.0 ? Colors.green : colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1),
                  ),

                  // Final Total Calculation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.totalPayment ?? 'Total Payment',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '\$${finalTotal.toStringAsFixed(2)}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: colorScheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // --- BOTTOM NAVIGATION BAR WITH REAL PLACEMENT LOGIC ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: Consumer(
              builder: (context, ref, child) {
                // Watch the placement state for loading indicator toggles
                final placementState = ref.watch(orderPlacementProvider);
                final isSubmitLoading = placementState.status == OrderPlacementStatus.loading;

                return ElevatedButton(
                  onPressed: isSubmitLoading
                      ? null // Disable button while loading to prevent double-taps
                      : () => _placeOrder(
                            l10n: l10n,
                            selectedAddress: selectedAddress,
                            selectedShipping: selectedShipping,
                            cartItems: cartItems,
                            appliedCoupon: appliedCoupon,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  // Show loading indicator if state is loading, otherwise show text
                  child: isSubmitLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          l10n?.checkoutPlaceOrder ?? 'Place Order',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _placeOrder({
    required AppLocalizations? l10n,
    required dynamic selectedAddress,
    required dynamic selectedShipping,
    required List<dynamic> cartItems,
    required dynamic appliedCoupon,
  }) async {
    setState(() => _validated = true);

    // Each missing section now marks itself above; the page scrolls to the
    // first one instead of announcing it in a toast at the bottom.
    if (selectedAddress == null) {
      await _scrollTo(_addressSectionKey);
      return;
    }
    if (selectedShipping == null) {
      await _scrollTo(_shippingSectionKey);
      return;
    }
    if (cartItems.isEmpty) {
      // Nothing on this page to attach an empty cart to, so it stays a message.
      _showSnack(l10n?.checkoutCartEmpty ?? 'Your cart is empty', isError: true);
      return;
    }

    // 1. BUNDLE THE CART ITEMS WITH CORRECT IDs FIX 🛠️
    final backendItemsPayload = cartItems.map((item) {
      return {
        // Use the real catalog productId instead of line item id
        "productId": item.productId.isNotEmpty ? item.productId : item.id,
        // Pass along the real variant ID instead of hardcoded null
        "productVariantId": item.productVariantId,
        "quantity": item.quantity,
      };
    }).toList();

    // 2. EXECUTE SUBMISSION CALL USING THE REAL IDs
    final success = await ref.read(orderPlacementProvider.notifier).submitOrder(
          addressId: selectedAddress.id, // REAL Selected Address ID
          shippingMethodId: selectedShipping.id, // REAL Selected Shipping Method ID
          couponCode: appliedCoupon?.code,
          items: backendItemsPayload,
        );

    // 3. HANDLE THE RESULT
    if (!mounted) return;
    final placementState = ref.read(orderPlacementProvider);

    if (success) {
      final orderNumber = placementState.createdOrderNumber ?? '';
      _showSnack(l10n?.checkoutOrderPlaced(orderNumber) ?? 'Order $orderNumber placed', isError: false);

      // Clear transactional operational states
      ref.read(cartProvider.notifier).clearCart();
      ref.read(appliedCouponProvider.notifier).state = null;
      ref.read(orderPlacementProvider.notifier).reset();

      // Redirect user to the home screen route
      context.go('/');
    } else {
      final message = placementState.errorMessage ?? '';
      _showSnack(l10n?.checkoutOrderFailed(message) ?? "Couldn't place your order. $message", isError: true);
    }
  }

  void _showSnack(String message, {required bool isError}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? theme.colorScheme.error : Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

/// Inline error shown directly beneath the checkout section it belongs to.
class _SectionError extends StatelessWidget {
  const _SectionError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 16, color: errorColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: errorColor, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
