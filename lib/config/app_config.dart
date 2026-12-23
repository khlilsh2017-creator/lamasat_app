class AppConfig {
  static const String storeName = 'لمسات منزلية';
  static const String storeSubtitle = 'ابن المختار للأدوات المنزلية سابقاً';
  static const String storeWebUrl = 'https://ibnalmukhtar.com';
  static const String workerUrl = 'https://go.ibnalmukhtar.com';
  static const String shareBaseUrl = 'https://wa.ibnalmukhtar.com';

  static String productShareUrl(int productId) =>
      '$shareBaseUrl/share?id=$productId';
  static const String storeId = 'main';
  static const String whatsappPhone = '967773266534';

  static const double sarRate = 140.0;
  static const double usdRate = 535.0;
  static const double yerNewMult = 3.0;

  static const double shippingInsideSanaa = 800.0;
  static const double shippingOutsideSanaa = 1500.0;
  static const int minWithdrawPointsYer = 2000;
}
