import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/payment_provider.dart';
import '../../../l10n/app_localizations.dart';

class CheckoutPaymentSelector extends ConsumerWidget {
  const CheckoutPaymentSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedMethod = ref.watch(selectedPaymentMethodProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.paymentMethod ?? 'Payment Method',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        _buildRow(
          context: context,
          ref: ref,
          id: 'visa_4242',
          title: '•••• •••• •••• 4242',
          subtitle: 'Expires 12/28',
          icon: Icons.credit_card_rounded,
          iconColor: const Color(0xFF1A1F71),
          currentSelection: selectedMethod,
        ),
        const SizedBox(height: 12),

        _buildRow(
          context: context,
          ref: ref,
          id: 'cod',
          title: 'Cash on Delivery',
          subtitle: 'Pay when you receive your order',
          icon: Icons.local_shipping_outlined,
          iconColor: Colors.green.shade600,
          currentSelection: selectedMethod,
        ),
      ],
    );
  }

  Widget _buildRow({
    required BuildContext context,
    required WidgetRef ref,
    required String id,
    required String title,
    String? subtitle,
    required IconData icon,
    required Color iconColor,
    required String currentSelection,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = currentSelection == id;

    return GestureDetector(
      onTap: () => ref.read(selectedPaymentMethodProvider.notifier).state = id,
      child: Container(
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? colorScheme.primary : Colors.grey.shade400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}