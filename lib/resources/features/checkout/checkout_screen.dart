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

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Delivery Address Section 📍
            const CheckoutAddressSelector(),

            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 24),

            // 2. Shipping Methods Section 🚚
            const ShippingSelectorWidget(),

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
              'Order Summary',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  // Subtotal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(color: Colors.grey, fontSize: 15)),
                      Text('\$${cartSubtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Dynamic Discount Row
                  if (discountAmount > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Discount', style: TextStyle(color: Colors.green, fontSize: 15)),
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
                      const Text('Shipping Fee', style: TextStyle(color: Colors.grey, fontSize: 15)),
                      Text(
                        shippingCost == 0.0 ? 'Free' : '\$${shippingCost.toStringAsFixed(2)}',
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
                      const Text('Total Payment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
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
                      : () async {
                    // GUARD CHECKS
                    if (selectedAddress == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select a delivery address!')),
                      );
                      return;
                    }

                    if (selectedShipping == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select a shipping method!')),
                      );
                      return;
                    }

                    if (cartItems.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Your cart is empty!')),
                      );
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
                      addressId: selectedAddress.id,           // REAL Selected Address ID
                      shippingMethodId: selectedShipping.id,   // REAL Selected Shipping Method ID
                      couponCode: appliedCoupon?.code,
                      items: backendItemsPayload,
                    );

                    // 3. HANDLE THE RESULT
                    if (context.mounted) {
                      if (success) {
                        final updatedState = ref.read(orderPlacementProvider);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Order ${updatedState.createdOrderNumber} Placed Successfully! 🎉'),
                            backgroundColor: Colors.green.shade700,
                          ),
                        );

                        // Clear transactional operational states
                        ref.read(cartProvider.notifier).clearCart();
                        ref.read(appliedCouponProvider.notifier).state = null;
                        ref.read(orderPlacementProvider.notifier).reset();

                        // Redirect user to the home screen route
                        context.go('/');
                      } else {
                        // The error message from backend will be shown here!
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed: ${placementState.errorMessage}'),
                            backgroundColor: theme.colorScheme.error,
                          ),
                        );
                      }
                    }
                  },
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
                      : const Text('Place Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}