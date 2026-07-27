import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// IMPORTANT: Adjust this import to point to where you saved the provider!
import '../../core/providers/shipping_provider.dart';
import '../../../l10n/app_localizations.dart';

class ShippingSelectorWidget extends ConsumerWidget {
  const ShippingSelectorWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final shippingFuture = ref.watch(shippingMethodsProvider);
    final selectedShipping = ref.watch(selectedShippingProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.shippingMethod ?? 'Shipping Method',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        shippingFuture.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Text(l10n?.shippingLoadFailed(err.toString()) ?? 'Error: $err'),
          data: (methods) {
            // Auto-select the first method if none is selected yet
            if (selectedShipping == null && methods.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ref.read(selectedShippingProvider.notifier).state = methods.first;
              });
            }

            return Column(
              children: methods.map((method) {
                final isSelected = selectedShipping?.id == method.id;

                return GestureDetector(
                  onTap: () {
                    ref.read(selectedShippingProvider.notifier).state = method;
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? colorScheme.primary.withOpacity(0.05) : theme.cardColor,
                      border: Border.all(
                        color: isSelected ? colorScheme.primary : Colors.grey.withOpacity(0.2),
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: isSelected ? colorScheme.primary : Colors.grey,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                method.estimatedDeliveryDays == 1
                                    ? (l10n?.estDeliveryOneDay ?? 'Est. delivery: 1 day')
                                    : (l10n?.estDeliveryDays('${method.estimatedDeliveryDays}') ??
                                        'Est. delivery: ${method.estimatedDeliveryDays} days'),
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          method.baseCost == 0.0
                              ? (l10n?.checkoutFree ?? 'Free')
                              : '\$${method.baseCost.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: method.baseCost == 0.0 ? Colors.green : colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}