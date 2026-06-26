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
}
