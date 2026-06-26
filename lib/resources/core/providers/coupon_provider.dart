import 'package:flutter_riverpod/legacy.dart';
import '../api/models/coupon_model.dart';

// Keeps track of the successfully applied coupon (defaults to null)
final appliedCouponProvider = StateProvider<CouponModel?>((ref) => null);