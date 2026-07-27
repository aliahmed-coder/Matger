import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

// Import your EXISTING address models and providers
import '../../core/api/models/address_model.dart';
import '../../core/providers/addresses_provider.dart';
import '../../../l10n/app_localizations.dart';

class CheckoutAddressSelector extends ConsumerWidget {
  const CheckoutAddressSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Listen to your existing backend addresses provider
    final addressesAsync = ref.watch(customerAddressesProvider);
    final selectedAddress = ref.watch(selectedCheckoutAddressProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n?.deliveryAddress ?? 'Delivery Address',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () {
                // FIXED: Changed from /profile/shipping-addresses to /checkout/shipping-addresses
                context.push('/checkout/shipping-addresses');
              },
              icon: const Icon(Icons.edit_location_alt_outlined, size: 16),
              label: Text(l10n?.manage ?? 'Manage', style: TextStyle(fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        addressesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text(l10n?.addressesLoadFailed(error.toString()) ?? 'Error: $error'),
          data: (addresses) {
            if (addresses.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n?.noAddressesFound ?? 'No addresses found',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      // FIXED: Changed from /profile/shipping-addresses to /checkout/shipping-addresses
                      onPressed: () => context.push('/checkout/shipping-addresses'),
                      child: Text(l10n?.addressAddNew ?? 'Add New Address'),
                    )
                  ],
                ),
              );
            }

            // Auto-select the default address if nothing is selected yet
            if (selectedAddress == null) {
              final defaultAddress = addresses.firstWhere(
                    (addr) => addr.isDefault,
                orElse: () => addresses.first,
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ref.read(selectedCheckoutAddressProvider.notifier).state = defaultAddress;
              });
            }

            final currentAddress = selectedAddress ?? addresses.first;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.location_on, color: colorScheme.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              currentAddress.label,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '• ${currentAddress.fullName}',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // 🛠️ FIX APPLIED HERE: Using formattedAddress
                        Text(
                          currentAddress.formattedAddress,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentAddress.phoneNumber,
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}