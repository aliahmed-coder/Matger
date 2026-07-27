import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/api/models/order_model.dart';
import '../../core/providers/order_provider.dart';
import '../../../l10n/app_localizations.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'processing':
      case 'shipped':
        return Colors.orange;
      case 'cancelled':
        return Colors.redAccent;
      default:
        return Colors.blueGrey;
    }
  }

  int _getStatusStepIndex(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'processing':
        return 1;
      case 'shipped':
        return 2;
      case 'delivered':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = _getStatusColor(order.status);
    final currentStep = _getStatusStepIndex(order.status);

    // Calculate if it's within the 14-day commercial return window
    final daysSinceOrder = DateTime.now().difference(order.createdAt).inDays;
    final isEligibleForReturn = order.status.toLowerCase() == 'delivered' && daysSinceOrder <= 14;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n?.orderDetailsTitle ?? 'Order Details', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: TOP SUMMARY BAR ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, yyyy · hh:mm a').format(order.createdAt),
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // --- SECTION 2: TIMELINE TRACKER ---
            Text(l10n?.orderTracking ?? 'Order Tracking', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: _buildTrackingTimeline(context, currentStep),
            ),

            const SizedBox(height: 24),

            // --- SECTION 3: ITEM SUMMARY ---
            Text(l10n?.itemsSummary ?? 'Items Summary', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.items.length,
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final item = order.items[index];
                return Row(
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.shopping_bag, color: colorScheme.primary, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.variantName ?? 'Standard Variant',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '\$${item.unitPrice.toStringAsFixed(2)} × ${item.quantity}',
                            style: TextStyle(color: colorScheme.primary, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${item.total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // --- SECTION 4: PAYMENT COST BREAKDOWN ---
            Text(l10n?.paymentBreakdown ?? 'Payment Breakdown', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildCostRow(context, 'Subtotal', '\$${order.subtotal.toStringAsFixed(2)}'),
                  if (order.discountAmount > 0) ...[
                    const SizedBox(height: 12),
                    _buildCostRow(
                      context,
                      'Discount ${order.couponCode != null ? "(${order.couponCode})" : ""}',
                      '-\$${order.discountAmount.toStringAsFixed(2)}',
                      isDiscount: true,
                    ),
                  ],
                  const SizedBox(height: 12),
                  _buildCostRow(
                    context,
                    'Shipping Fee',
                    order.shippingFee == 0.0
                        ? (l10n?.checkoutFree ?? 'Free')
                        : '\$${order.shippingFee.toStringAsFixed(2)}',
                    isFreeShipping: order.shippingFee == 0.0,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n?.totalPaid ?? 'Total Paid', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        '\$${order.total.toStringAsFixed(2)}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // --- SECTION 5: RETURNS & REFUNDS ACTIONS PANEL ---
            if (isEligibleForReturn) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Need to return an item?',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'You can easily request a partial or full product return and store refund within our 14-day commercial window protection guideline.',
                      style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _showReturnBottomSheet(context),
                        icon: const Icon(Icons.assignment_return_outlined, size: 20),
                        label: Text(l10n?.requestReturn ?? 'Request Return / Refund', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(BuildContext context, String title, String value, {bool isDiscount = false, bool isFreeShipping = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: isDiscount ? Colors.green : Colors.grey, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: isDiscount || isFreeShipping ? Colors.green : Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingTimeline(BuildContext context, int activeStep) {
    final stages = ['Placed', 'Processing', 'Shipped', 'Delivered'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(stages.length, (index) {
        final isCompleted = index <= activeStep;
        final isCurrent = index == activeStep;

        return Expanded(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.green : Colors.grey.shade200,
                      shape: BoxShape.circle,
                      border: isCurrent ? Border.all(color: Colors.green.shade200, width: 4) : null,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.radio_button_off,
                      color: isCompleted ? Colors.white : Colors.grey.shade400,
                      size: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stages[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCurrent ? Colors.black : Colors.grey,
                    ),
                  ),
                ],
              ),
              if (index < stages.length - 1)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Container(
                      height: 3,
                      color: index < activeStep ? Colors.green : Colors.grey.shade200,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // --- MODAL SHEEET WORKFLOW INTERACTIVE COMPONENT ---
  void _showReturnBottomSheet(BuildContext context) {
    final returnReasons = [
      'Item damaged on arrival',
      'Incorrect size or variation received',
      'Product quality below expectations',
      'Changed mind / Item no longer needed',
      'Defective mechanics or materials'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // StatefulBuilder preserves check selections and local tracking states
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Consumer(
              builder: (context, ref, child) {
                // Read instances inside the popup context
                final returnState = ref.watch(returnRequestProvider);

                return Container(
                  padding: EdgeInsets.only(
                    top: 24,
                    left: 20,
                    right: 20,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Return Itemization',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 22),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Text(
                        'Select products and individual quantities eligible for verification.',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 16),

                      // Hardcoded visual/functional local container inside the return workflow
                      const ReturnFormContent(reasons: [
                        'Item damaged on arrival',
                        'Incorrect size or variation received',
                        'Product quality below expectations',
                        'Changed mind / Item no longer needed',
                        'Defective mechanics or materials'
                      ]),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// Extracted internal dynamic tracking module to safely preserve selection actions
class ReturnFormContent extends StatefulWidget {
  final List<String> reasons;

  const ReturnFormContent({super.key, required this.reasons});

  @override
  State<ReturnFormContent> createState() => _ReturnFormContentState();
}

class _ReturnFormContentState extends State<ReturnFormContent> {
  final Map<String, bool> _selectedItems = {};
  final Map<String, int> _quantities = {};
  String? _chosenReason;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Look back up to pull order information directly from ancestral widget tree context
    final orderDetailScreen = context.findAncestorWidgetOfExactType<OrderDetailScreen>();
    if (orderDetailScreen == null) return const SizedBox.shrink();
    final order = orderDetailScreen.order;

    // Prefill data keys on clean initialization pass
    for (var item in order.items) {
      _selectedItems.putIfAbsent(item.id, () => false);
      _quantities.putIfAbsent(item.id, () => 1);
    }

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Items selection list widget section
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 200),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: order.items.length,
            itemBuilder: (context, index) {
              final item = order.items[index];
              final isChecked = _selectedItems[item.id] ?? false;

              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: theme.colorScheme.primary,
                title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text(item.variantName ?? 'Standard Variation', style: const TextStyle(fontSize: 12)),
                value: isChecked,
                onChanged: (val) {
                  setState(() {
                    _selectedItems[item.id] = val ?? false;
                  });
                },
                secondary: isChecked
                    ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20, color: Colors.grey),
                      onPressed: (_quantities[item.id] ?? 1) > 1
                          ? () => setState(() => _quantities[item.id] = (_quantities[item.id] ?? 1) - 1)
                          : null,
                    ),
                    Text('${_quantities[item.id]}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.grey),
                      onPressed: (_quantities[item.id] ?? 1) < item.quantity
                          ? () => setState(() => _quantities[item.id] = (_quantities[item.id] ?? 1) + 1)
                          : null,
                    ),
                  ],
                )
                    : Text(l10n?.qtyLabel('${item.quantity}') ?? 'Qty: ${item.quantity}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              );
            },
          ),
        ),

        const SizedBox(height: 16),
        Text(l10n?.returnReason ?? 'Reason for Return', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),

        // Reason drop-down input selector field
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _chosenReason,
              hint: Text(l10n?.selectReason ?? 'Select a reason', style: TextStyle(fontSize: 14, color: Colors.grey)),
              items: widget.reasons.map((r) {
                return DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _chosenReason = val),
            ),
          ),
        ),

        const SizedBox(height: 16),
        Text(l10n?.additionalNotes ?? 'Additional Notes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),

        // Text field input module for clarification items
        TextField(
          controller: _notesController,
          maxLines: 3,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: l10n?.returnNotesHint ?? 'Tell us what went wrong',
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          ),
        ),

        const SizedBox(height: 24),

        // Reactive Execution Trigger Button Block
        Consumer(
          builder: (context, ref, child) {
            final requestState = ref.watch(returnRequestProvider);
            final isLoading = requestState.status == ReturnStatus.loading;

            return SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: isLoading
                    ? null
                    : () async {
                  // Gather checked items matrix maps
                  final List<Map<String, dynamic>> compiledPayloadItems = [];
                  _selectedItems.forEach((itemId, isSelected) {
                    if (isSelected) {
                      compiledPayloadItems.add({
                        "orderItemId": itemId,
                        "quantity": _quantities[itemId] ?? 1,
                      });
                    }
                  });

                  // Execution validation criteria tests
                  if (compiledPayloadItems.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n?.returnPickItem ?? 'Pick at least one item to return')),
                    );
                    return;
                  }
                  if (_chosenReason == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n?.returnPickReason ?? 'Choose a reason for the return')),
                    );
                    return;
                  }

                  // Execute submission dispatch to simulation providers
                  final success = await ref.read(returnRequestProvider.notifier).submitReturnRequest(
                    orderId: order.id,
                    reason: _chosenReason!,
                    notes: _notesController.text.trim(),
                    items: compiledPayloadItems,
                  );

                  if (context.mounted) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.green,
                          content: Text(l10n?.returnSubmitted ?? 'Return request submitted'),
                        ),
                      );
                      ref.read(returnRequestProvider.notifier).reset();
                      Navigator.pop(context); // Dismiss Modal

                      // IMPORTANT: Refresh the order history list so the status updates visually
                      ref.invalidate(orderHistoryProvider);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.redAccent,
                          content: Text(requestState.errorMessage ?? 'An error occurred'),
                        ),
                      );
                    }
                  }
                },
                child: isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text(l10n?.submitRequest ?? 'Submit Request', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            );
          },
        ),
      ],
    );
  }
}