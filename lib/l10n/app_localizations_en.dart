// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get discover => 'Discover';

  @override
  String get searchHint => 'Search for products...';

  @override
  String get myProfile => 'My Profile';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get guestUser => 'Guest User';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get account => 'Account';

  @override
  String get orderHistory => 'Order History';

  @override
  String get shippingAddresses => 'Shipping Addresses';

  @override
  String get paymentMethods => 'Payment Methods';

  @override
  String get settings => 'Settings';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get language => 'Language';

  @override
  String get logOut => 'Log Out';

  @override
  String get navHome => 'Home';

  @override
  String get navCart => 'Cart';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navProfile => 'Profile';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryShoes => 'Shoes';

  @override
  String get categoryApparel => 'Apparel';

  @override
  String get categoryAccessories => 'Accessories';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get tryAdjustingSearch => 'Try adjusting your search or category.';

  @override
  String get addedToCart => 'added to cart!';

  @override
  String get myCart => 'My Cart';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get yourCartIsEmpty => 'Your cart is empty';

  @override
  String get emptyCartSubtitle => 'Looks like you haven\'t added anything yet.';

  @override
  String get totalPayment => 'Total Payment';

  @override
  String get checkout => 'Checkout';

  @override
  String get proceedingToCheckout => 'Proceeding to Checkout...';

  @override
  String get cartItemSize => 'Size';

  @override
  String get savedItems => 'Saved Items';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get emptyFavoritesSubtitle => 'Tap the heart on a product to save it.';

  @override
  String get selectColor => 'Select Color';

  @override
  String get selectSizeAndColorValidation => 'Please select a size and color!';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorGrey => 'Grey';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorRed => 'Red';

  @override
  String get colorCustom => 'Custom';

  @override
  String reviewsCount(Object count) {
    return '($count Reviews)';
  }

  @override
  String get selectSize => 'Select Size';

  @override
  String get description => 'Description';

  @override
  String get dummyDescription =>
      'This is a premium quality product designed for maximum comfort and durability. Perfect for everyday use. Made with high-grade materials to ensure it lasts a lifetime.';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get savedCards => 'Saved Cards';

  @override
  String cardExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get addNewCard => 'Add New Card';

  @override
  String get addingCardsDisabled => 'Adding cards disabled in demo mode';

  @override
  String get digitalWalletsAndOthers => 'Digital Wallets & Others';

  @override
  String get applePay => 'Apple Pay';

  @override
  String get googlePay => 'Google Pay';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get cashOnDeliverySubtitle => 'Pay when you receive your order';

  @override
  String get checkoutOrderSummary => 'Order Summary';

  @override
  String get checkoutSubtotal => 'Subtotal';

  @override
  String get checkoutDiscount => 'Discount';

  @override
  String get checkoutShippingFee => 'Shipping Fee';

  @override
  String get checkoutFree => 'Free';

  @override
  String get checkoutPlaceOrder => 'Place Order';

  @override
  String get checkoutSelectAddress => 'Choose a delivery address';

  @override
  String get checkoutSelectShipping => 'Choose a shipping method';

  @override
  String get checkoutCartEmpty => 'Your cart is empty';

  @override
  String checkoutOrderPlaced(String number) {
    return 'Order $number placed';
  }

  @override
  String checkoutOrderFailed(String message) {
    return 'Couldn\'t place your order. $message';
  }

  @override
  String get addressLabelField => 'Label (e.g. Home, Work)';

  @override
  String get addressFullName => 'Full name';

  @override
  String get addressPhone => 'Phone number';

  @override
  String get addressCity => 'City';

  @override
  String get addressArea => 'Area / neighborhood';

  @override
  String get addressStreet => 'Street name / no.';

  @override
  String get addressBuilding => 'Bldg / block';

  @override
  String get addressFloor => 'Floor';

  @override
  String get addressApt => 'Apt no.';

  @override
  String get addressPostalCode => 'Postal code (optional)';

  @override
  String get addressDeliveryNotes => 'Delivery notes (optional)';

  @override
  String get addressDefaultLocked =>
      'To remove this as default, set a different address as default first.';

  @override
  String addressLoadFailed(String error) {
    return 'Couldn\'t load your addresses. $error';
  }

  @override
  String get addressNoneSaved => 'No saved addresses';

  @override
  String get addressDeleted => 'Address deleted';

  @override
  String get addressDefaultBadge => 'Default';

  @override
  String get addressEnterLabel => 'Name this address';

  @override
  String get addressEnterFullName => 'Enter the recipient\'s name';

  @override
  String get addressEnterPhone => 'Enter a phone number';

  @override
  String get addressEnterCity => 'Enter the city';

  @override
  String get addressEnterArea => 'Enter the area';

  @override
  String get addressEnterStreet => 'Enter the street';

  @override
  String get authFullName => 'Full Name';

  @override
  String get authFullNameHint => 'Enter your full name';

  @override
  String get authEmail => 'Email Address';

  @override
  String get authEmailHint => 'Enter your email address';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authConfirmPassword => 'Confirm Password';

  @override
  String get authConfirmPasswordHint => 'Re-enter your password';

  @override
  String get addressAddNew => 'Add New Address';

  @override
  String get addressEditTitle => 'Edit Address';

  @override
  String get orderDetailsTitle => 'Order Details';

  @override
  String get orderTracking => 'Order Tracking';

  @override
  String get itemsSummary => 'Items Summary';

  @override
  String get paymentBreakdown => 'Payment Breakdown';

  @override
  String get totalPaid => 'Total Paid';

  @override
  String get requestReturn => 'Request Return / Refund';

  @override
  String qtyLabel(String count) {
    return 'Qty: $count';
  }

  @override
  String get returnReason => 'Reason for Return';

  @override
  String get selectReason => 'Select a reason';

  @override
  String get additionalNotes => 'Additional Notes';

  @override
  String get returnNotesHint => 'Tell us what went wrong';

  @override
  String get returnPickItem => 'Pick at least one item to return';

  @override
  String get returnPickReason => 'Choose a reason for the return';

  @override
  String get returnSubmitted => 'Return request submitted';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String get reviewHint => 'Share your experience with this product';

  @override
  String get reviewNeedsComment => 'Write a comment before submitting';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get writeReview => 'Write Review';

  @override
  String reviewsLoadFailed(String error) {
    return 'Couldn\'t load reviews. $error';
  }

  @override
  String get noReviewsYet => 'No reviews yet. Be the first to review!';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemDefault => 'System Default';

  @override
  String ordersLoadFailed(String error) {
    return 'Couldn\'t load your orders. $error';
  }

  @override
  String get totalLabel => 'Total: ';

  @override
  String get catalogLoadFailed => 'Couldn\'t load the catalogue';

  @override
  String get retry => 'Retry';

  @override
  String get profileLoadFailed => 'Couldn\'t load your profile.';

  @override
  String get manage => 'Manage';

  @override
  String addressesLoadFailed(String error) {
    return 'Couldn\'t load your addresses. $error';
  }

  @override
  String get promoHint => 'Enter code (e.g. WELCOME10)';

  @override
  String get apply => 'Apply';

  @override
  String shippingLoadFailed(String error) {
    return 'Couldn\'t load shipping methods. $error';
  }

  @override
  String get deliveryAddress => 'Delivery Address';

  @override
  String get shippingMethod => 'Shipping Method';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get createAccount => 'Create Account';

  @override
  String get signIn => 'Sign In';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get noAccountYet => 'Don\'t have an account? ';

  @override
  String get accountCreated => 'Account created';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get signInToAccount => 'Sign in to your account';

  @override
  String get authEnterName => 'Enter your name';

  @override
  String get authEnterEmail => 'Enter your email';

  @override
  String get authEnterValidEmail => 'Enter a valid email';

  @override
  String get authPasswordRequired => 'Enter your password';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get authPasswordNeedsUpper => 'Add at least one uppercase letter';

  @override
  String get authPasswordNeedsLower => 'Add at least one lowercase letter';

  @override
  String get authConfirmRequired => 'Confirm your password';

  @override
  String get authPasswordsMismatch => 'Passwords don\'t match';

  @override
  String get noAddressesFound => 'No addresses found';

  @override
  String estDeliveryDays(String days) {
    return 'Est. delivery: $days days';
  }

  @override
  String get estDeliveryOneDay => 'Est. delivery: 1 day';
}
