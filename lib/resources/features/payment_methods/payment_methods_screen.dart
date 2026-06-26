import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/app_localizations.dart'; // Ensure this matches your l10n file path

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  // We will manage a mock "selected" state so the UI reacts when tapped!
  String _selectedMethod = 'visa_4242';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!; // Access localization definitions

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.paymentMethods,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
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
            // --- SAVED CARDS SECTION ---
            Text(
              l10n.savedCards,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 12),
            _buildPaymentOption(
              context: context,
              id: 'visa_4242',
              title: '•••• •••• •••• 4242',
              subtitle: l10n.cardExpires('12/28'),
              icon: Icons.credit_card_rounded,
              iconColor: const Color(0xFF1A1F71), // Visa Blue
              isSelected: _selectedMethod == 'visa_4242',
              onTap: () => setState(() => _selectedMethod = 'visa_4242'),
            ),
            const SizedBox(height: 16),

            // Add New Card Button
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.addingCardsDisabled)),
                );
              },
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: Text(l10n.addNewCard, style: const TextStyle(fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary.withOpacity(0.3), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),

            const SizedBox(height: 32),

            // --- DIGITAL WALLETS SECTION ---
            Text(
              l10n.digitalWalletsAndOthers,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 12),

            // Apple Pay
            _buildPaymentOption(
              context: context,
              id: 'apple_pay',
              title: l10n.applePay,
              icon: Icons.apple,
              iconColor: Colors.black,
              isSelected: _selectedMethod == 'apple_pay',
              onTap: () => setState(() => _selectedMethod = 'apple_pay'),
            ),
            const SizedBox(height: 12),

            // Google Pay
            _buildPaymentOption(
              context: context,
              id: 'google_pay',
              title: l10n.googlePay,
              icon: Icons.wallet,
              iconColor: const Color(0xFF4285F4), // Google Blue
              isSelected: _selectedMethod == 'google_pay',
              onTap: () => setState(() => _selectedMethod = 'google_pay'),
            ),
            const SizedBox(height: 12),

            // Cash on Delivery
            _buildPaymentOption(
              context: context,
              id: 'cod',
              title: l10n.cashOnDelivery,
              subtitle: l10n.cashOnDeliverySubtitle,
              icon: Icons.local_shipping_outlined,
              iconColor: Colors.green.shade600,
              isSelected: _selectedMethod == 'cod',
              onTap: () => setState(() => _selectedMethod = 'cod'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget to build premium selectable rows ---
  Widget _buildPaymentOption({
    required BuildContext context,
    required String id,
    required String title,
    String? subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? colorScheme.primary.withOpacity(0.05) : theme.cardColor,
        border: Border.all(
          color: isSelected ? colorScheme.primary : Colors.grey.withOpacity(0.2),
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isSelected
            ? []
            : [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                // Payment Icon Container
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 16),

                // Text Area
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Radio Selection Indicator
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: isSelected ? colorScheme.primary : Colors.grey.shade400,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}