import 'package:flutter_riverpod/legacy.dart';

// Default checkout payment method is 'visa_4242'
final selectedPaymentMethodProvider = StateProvider<String>((ref) => 'visa_4242');