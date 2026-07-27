import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the cart items from the Riverpod provider
    final cartItems = ref.watch(cartProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // --- FIXED: Safe null check fallback to prevent crashes ---
    final l10n = AppLocalizations.of(context);

    // Calculate the total price of all items dynamically
    final double totalPrice = cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n?.myCart ?? 'My Cart', // Safe fallback
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
        ),
        centerTitle: false,
        actions: [
          // A quick button to clear the whole cart
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              onPressed: () {
                ref.read(cartProvider.notifier).clearCart();
              },
              tooltip: l10n?.clearCart ?? 'Clear Cart', // Safe fallback
            ),
        ],
      ),
      // If the cart is empty, show localized empty state. Otherwise, show list.
      body: cartItems.isEmpty
          ? RefreshIndicator(
              onRefresh: () => ref.read(cartProvider.notifier).fetchCart(),
              // Scrollable so the empty state can still be pulled to refresh —
              // useful when the cart was filled on another device.
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),
                  Icon(Icons.shopping_cart_outlined, size: 100, color: colorScheme.secondary),
                  const SizedBox(height: 24),
                  Text(
                    l10n?.yourCartIsEmpty ?? 'Your cart is empty', // Safe fallback
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n?.emptyCartSubtitle ?? 'Looks like you haven\'t added anything yet.', // Safe fallback
                    style: TextStyle(color: colorScheme.secondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => ref.read(cartProvider.notifier).fetchCart(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return _buildCartItemCard(context, ref, item, theme, colorScheme, l10n);
                      },
                    ),
                  ),
                ),
                // The Checkout Bottom Bar
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n?.totalPayment ?? 'Total Payment', // Safe fallback
                              style: theme.textTheme.titleMedium?.copyWith(color: colorScheme.secondary),
                            ),
                            Text(
                              '\$${totalPrice.toStringAsFixed(2)}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              context.push('/checkout');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n?.proceedingToCheckout ?? 'Proceeding to Checkout...')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: Text(
                              l10n?.checkout ?? 'Checkout', // Safe fallback
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // A helper method to build each item card (Supports RTL perfectly)
  Widget _buildCartItemCard(
    BuildContext context,
    WidgetRef ref,
    CartItem item,
    ThemeData theme,
    ColorScheme colorScheme,
    AppLocalizations? l10n, // --- FIXED: Made nullable ---
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          // Image Box
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.shopping_bag, color: colorScheme.secondary),
          ),
          const SizedBox(width: 16),

          // Details Stack
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Localized attributes display logic
                if (item.size != null || item.color != null)
                  Text(
                    '${item.color ?? ''} ${item.size != null ? '· ${l10n?.cartItemSize ?? "Size"} ${item.size}' : ''}', // Safe fallback
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.secondary),
                  ),
                const SizedBox(height: 8),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // Counter Controls Container
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                onPressed: () {
                  ref.read(cartProvider.notifier).removeFromCart(item.id);
                },
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (item.quantity > 1) {
                          final cartNotifier = ref.read(cartProvider.notifier);
                          cartNotifier.removeFromCart(item.id);
                          cartNotifier.addToCart(item.copyWith(quantity: item.quantity - 1));
                        } else {
                          ref.read(cartProvider.notifier).removeFromCart(item.id);
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Icon(Icons.remove, size: 16),
                      ),
                    ),
                    Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    InkWell(
                      onTap: () {
                        ref.read(cartProvider.notifier).addToCart(item.copyWith(quantity: 1));
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Icon(Icons.add, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
