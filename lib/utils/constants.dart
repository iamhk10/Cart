/// Business rules and app-wide constants.
class AppConstants {
  static const String appName = 'Cart';
  static const String developer = 'ΣTΣЯПITY';
  static const String version = '1.0.0';
  static const String privacyUrl =
      'https://github.com/iamhk10/Cart/blob/main/PRIVACY.md';

  static const int expressFreeAbove = 199;
  static const int standardFreeAbove = 499;
  static const int expressFee = 29;
  static const int standardFee = 49;
  static const int platformFee = 5;

  static const int upiOfferAmount = 25;
  static const int upiOfferMinSubtotal = 499;

  static const int welcomeCoins = 100;
  static const int coinsEarnPercent = 2; // of the amount paid
  static const int coinsRedeemCapPercent = 10; // of the eligible subtotal

  static const int maxRecentSearches = 8;
  static const List<String> trendingSearches = <String>[
    'atta',
    'earbuds',
    'kurta',
    'charger',
    'bottle',
    'under 299',
  ];
}

class Routes {
  static const String home = '/';
  static const String search = '/search';
  static const String product = '/product';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String confirmation = '/confirmation';
  static const String orderDetail = '/order';
  static const String wishlist = '/wishlist';
  static const String addresses = '/addresses';
  static const String privacy = '/privacy';
}
