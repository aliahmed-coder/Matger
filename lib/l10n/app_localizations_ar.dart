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

  @override
  String get checkoutOrderSummary => 'ملخص الطلب';

  @override
  String get checkoutSubtotal => 'المجموع الفرعي';

  @override
  String get checkoutDiscount => 'الخصم';

  @override
  String get checkoutShippingFee => 'رسوم الشحن';

  @override
  String get checkoutFree => 'مجانًا';

  @override
  String get checkoutPlaceOrder => 'تأكيد الطلب';

  @override
  String get checkoutSelectAddress => 'اختر عنوان التوصيل';

  @override
  String get checkoutSelectShipping => 'اختر طريقة الشحن';

  @override
  String get checkoutCartEmpty => 'سلة التسوق فارغة';

  @override
  String checkoutOrderPlaced(String number) {
    return 'تم تقديم الطلب $number';
  }

  @override
  String checkoutOrderFailed(String message) {
    return 'تعذر تقديم الطلب. $message';
  }

  @override
  String get addressLabelField => 'التسمية (مثل: المنزل، العمل)';

  @override
  String get addressFullName => 'الاسم الكامل';

  @override
  String get addressPhone => 'رقم الهاتف';

  @override
  String get addressCity => 'المدينة';

  @override
  String get addressArea => 'المنطقة / الحي';

  @override
  String get addressStreet => 'اسم الشارع / رقمه';

  @override
  String get addressBuilding => 'المبنى / القطاع';

  @override
  String get addressFloor => 'الطابق';

  @override
  String get addressApt => 'رقم الشقة';

  @override
  String get addressPostalCode => 'الرمز البريدي (اختياري)';

  @override
  String get addressDeliveryNotes => 'ملاحظات التوصيل (اختياري)';

  @override
  String get addressDefaultLocked =>
      'لإلغاء هذا العنوان الافتراضي، اختر عنوانًا آخر كافتراضي أولاً.';

  @override
  String addressLoadFailed(String error) {
    return 'تعذر تحميل العناوين. $error';
  }

  @override
  String get addressNoneSaved => 'لا توجد عناوين محفوظة';

  @override
  String get addressDeleted => 'تم حذف العنوان';

  @override
  String get addressDefaultBadge => 'افتراضي';

  @override
  String get addressEnterLabel => 'أدخل تسمية للعنوان';

  @override
  String get addressEnterFullName => 'أدخل اسم المستلم';

  @override
  String get addressEnterPhone => 'أدخل رقم هاتف';

  @override
  String get addressEnterCity => 'أدخل المدينة';

  @override
  String get addressEnterArea => 'أدخل المنطقة';

  @override
  String get addressEnterStreet => 'أدخل اسم الشارع';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authFullNameHint => 'أدخل اسمك الكامل';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get addressAddNew => 'إضافة عنوان جديد';

  @override
  String get addressEditTitle => 'تعديل العنوان';

  @override
  String get orderDetailsTitle => 'تفاصيل الطلب';

  @override
  String get orderTracking => 'تتبع الطلب';

  @override
  String get itemsSummary => 'ملخص المنتجات';

  @override
  String get paymentBreakdown => 'تفاصيل الدفع';

  @override
  String get totalPaid => 'الإجمالي المدفوع';

  @override
  String get requestReturn => 'طلب إرجاع / استرداد';

  @override
  String qtyLabel(String count) {
    return 'الكمية: $count';
  }

  @override
  String get returnReason => 'سبب الإرجاع';

  @override
  String get selectReason => 'اختر سببًا';

  @override
  String get additionalNotes => 'ملاحظات إضافية';

  @override
  String get returnNotesHint => 'أخبرنا ما المشكلة';

  @override
  String get returnPickItem => 'اختر منتجًا واحدًا على الأقل للإرجاع';

  @override
  String get returnPickReason => 'اختر سبب الإرجاع';

  @override
  String get returnSubmitted => 'تم إرسال طلب الإرجاع';

  @override
  String get submitRequest => 'إرسال الطلب';

  @override
  String get reviewHint => 'شاركنا تجربتك مع المنتج';

  @override
  String get reviewNeedsComment => 'اكتب تعليقًا قبل الإرسال';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get writeReview => 'كتابة تقييم';

  @override
  String reviewsLoadFailed(String error) {
    return 'تعذر تحميل التقييمات. $error';
  }

  @override
  String get noReviewsYet => 'لا توجد تقييمات بعد. كن أول من يقيّم!';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get systemDefault => 'إعداد النظام';

  @override
  String ordersLoadFailed(String error) {
    return 'تعذر تحميل الطلبات. $error';
  }

  @override
  String get totalLabel => 'الإجمالي: ';

  @override
  String get catalogLoadFailed => 'تعذر تحميل المنتجات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get profileLoadFailed => 'تعذر تحميل الملف الشخصي.';

  @override
  String get manage => 'إدارة';

  @override
  String addressesLoadFailed(String error) {
    return 'تعذر تحميل العناوين. $error';
  }

  @override
  String get promoHint => 'أدخل الكود (مثل: WELCOME10)';

  @override
  String get apply => 'تطبيق';

  @override
  String shippingLoadFailed(String error) {
    return 'تعذر تحميل طرق الشحن. $error';
  }

  @override
  String get deliveryAddress => 'عنوان التوصيل';

  @override
  String get shippingMethod => 'طريقة الشحن';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get noAccountYet => 'ليس لديك حساب؟ ';

  @override
  String get accountCreated => 'تم إنشاء الحساب';

  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get createYourAccount => 'أنشئ حسابك';

  @override
  String get signInToAccount => 'سجل الدخول إلى حسابك';

  @override
  String get authEnterName => 'أدخل اسمك';

  @override
  String get authEnterEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get authEnterValidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get authPasswordRequired => 'أدخل كلمة المرور';

  @override
  String get authPasswordTooShort => 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';

  @override
  String get authPasswordNeedsUpper => 'أضف حرفًا كبيرًا واحدًا على الأقل';

  @override
  String get authPasswordNeedsLower => 'أضف حرفًا صغيرًا واحدًا على الأقل';

  @override
  String get authConfirmRequired => 'أكد كلمة المرور';

  @override
  String get authPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get noAddressesFound => 'لا توجد عناوين';

  @override
  String estDeliveryDays(String days) {
    return 'التوصيل خلال $days أيام';
  }

  @override
  String get estDeliveryOneDay => 'التوصيل خلال يوم واحد';
}
