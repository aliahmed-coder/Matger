// lib/resources/core/widgets/promo_code_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../core/providers/coupon_provider.dart';
import '../api/models/coupon_model.dart';
import '../../../l10n/app_localizations.dart';
import '../api/network/api_client.dart'; // Make sure this path points to your ApiClient

class PromoCodeWidget extends ConsumerStatefulWidget {
  const PromoCodeWidget({super.key});

  @override
  ConsumerState<PromoCodeWidget> createState() => _PromoCodeWidgetState();
}

class _PromoCodeWidgetState extends ConsumerState<PromoCodeWidget> {
  final _controller = TextEditingController();
  String? _errorMessage;
  bool _isLoading = false;

  Future<void> _validateAndApplyCoupon() async {
    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Send the coupon code to your .NET Backend
      // FIXED: Changed payload key from 'couponCode' to 'code' to match the C# backend requirements
      final response = await apiClient.post(
        'cart/coupon',
        data: {'code': code},
      );

      if (response.statusCode == 200 && response.data != null) {
        // 2. Extract the discount amount calculated by the backend
        final double discountAmount = (response.data['discountAmount'] as num?)?.toDouble() ?? 0.0;

        // 3. Update Riverpod state with the actual backend values
        ref.read(appliedCouponProvider.notifier).state = CouponModel(
          code: code,
          discountValue: discountAmount,
          isPercentage: false, // We use false because the backend already calculated the exact flat amount!
        );
      }
    } on DioException catch (e) {
      // Catch backend validation errors (e.g., "Coupon Expired", "Invalid Code")
      setState(() {
        _errorMessage = e.response?.data?['message'] ?? 'Invalid or expired promo code.';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removeCoupon() async {
    // Optional: Tell the backend to remove the coupon so it updates the server-side cart
    try {
      await apiClient.delete('cart/coupon');
    } catch (e) {
      print('Failed to remove coupon from backend: $e');
    }

    // Clear the UI and Riverpod state
    _controller.clear();
    ref.read(appliedCouponProvider.notifier).state = null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appliedCoupon = ref.watch(appliedCouponProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Promo Code',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (appliedCoupon == null) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: l10n?.promoHint ?? 'Enter code (e.g. WELCOME10)',
                    errorText: _errorMessage,
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: _isLoading ? null : _validateAndApplyCoupon,
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(l10n?.apply ?? 'Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.05),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.confirmation_number_outlined, color: Colors.green, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Code "${appliedCoupon.code}" Applied!',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.grey, size: 20),
                  onPressed: _removeCoupon, // Hooked up the remove function!
                )
              ],
            ),
          ),
        ],
      ],
    );
  }
}