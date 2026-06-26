// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get discover => 'اكتشف';

  @override
  String get searchHint => 'ابحث عن المنتجات...';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get guestUser => 'مستخدم ضيف';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get account => 'الحساب';

  @override
  String get orderHistory => 'سجل الطلبات';

  @override
  String get shippingAddresses => 'عناوين الشحن';

  @override
  String get paymentMethods => 'طرق الدفع';

  @override
  String get settings => 'الإعدادات';

  @override
  String get pushNotifications => 'الإشعارات';

  @override
  String get language => 'اللغة';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCart => 'العربة';

  @override
  String get navFavorites => 'المفضلة';

  @override
  String get navProfile => 'حسابي';

  @override
  String get categoryAll => 'الكل';

  @override
  String get categoryShoes => 'أحذية';

  @override
  String get categoryApparel => 'ملابس';

  @override
  String get categoryAccessories => 'إكسسوارات';

  @override
  String get categoryElectronics => 'إلكترونيات';

  @override
  String get noProductsFound => 'لم يتم العثور على منتجات';

  @override
  String get tryAdjustingSearch => 'جرّب تعديل البحث أو القسم الاستعراضي.';

  @override
  String get addedToCart => 'تمت الإضافة إلى العربة!';

  @override
  String get myCart => 'عربتي';

  @override
  String get clearCart => 'مسح العربة';

  @override
  String get yourCartIsEmpty => 'عربة التسوق فارغة';

  @override
  String get emptyCartSubtitle => 'يبدو أنك لم تقم بإضافة أي شيء بعد.';

  @override
  String get totalPayment => 'إجمالي الدفع';

  @override
  String get checkout => 'الدفع';

  @override
  String get proceedingToCheckout => 'جاري الانتقال لإتمام الشراء...';

  @override
  String get cartItemSize => 'المقاس';

  @override
  String get savedItems => 'العناصر المحفوظة';

  @override
  String get noFavoritesYet => 'المفضلة فارغة';

  @override
  String get emptyFavoritesSubtitle =>
      'اضغط على أيقونة القلب في المنتج لحفظه هنا.';

  @override
  String get selectColor => 'اختر اللون';

  @override
  String get selectSizeAndColorValidation =>
      'الرجاء اختيار المقاس واللون أولاً!';

  @override
  String get colorBlack => 'أسود';

  @override
  String get colorGrey => 'رمادي';

  @override
  String get colorBrown => 'بني';

  @override
  String get colorRed => 'أحمر';

  @override
  String get colorCustom => 'مخصص';

  @override
  String reviewsCount(Object count) {
    return '($count تقييم)';
  }

  @override
  String get selectSize => 'اختر المقاس';

  @override
  String get description => 'الوصف';

  @override
  String get dummyDescription =>
      'هذا المنتج مصنوع بجودة ممتازة ومصمم خصيصاً لتوفير أقصى درجات الراحة والمتانة اليومية. تم تصنيعه باستخدام مواد عالية الكفاءة لتضمن بقائه طويلاً.';

  @override
  String get addToCart => 'إضافة إلى العربة';

  @override
  String get savedCards => 'البطاقات المحفوظة';

  @override
  String cardExpires(String date) {
    return 'تنتهي صلاحيتها في $date';
  }

  @override
  String get addNewCard => 'إضافة بطاقة جديدة';

  @override
  String get addingCardsDisabled => 'إضافة البطاقات معطلة في الوضع التجريبي';

  @override
  String get digitalWalletsAndOthers => 'المحافظ الرقمية وغيرها';

  @override
  String get applePay => 'آبل باي';

  @override
  String get googlePay => 'جوجل باي';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get cashOnDeliverySubtitle => 'الدفع عند استلام طلبك';
}
