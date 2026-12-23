import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../services/store_api_service.dart';

class StoreState extends ChangeNotifier {
  final StoreApiService api;

  StoreState({StoreApiService? apiService})
      : api = apiService ?? StoreApiService();

  bool isDarkMode = false;
  bool insideSanaa = true;
  StoreCurrency currency = StoreCurrency.yer;
  List<Product> products = [];
  List<Product> searchResults = [];
  List<CategoryItem> categories = [];
  List<FeaturedSectionConfig> featuredSections = [];
  Map<String, List<Product>> featuredProducts = {};
  final Map<int, Product> _fullProductCache = {};

  List<DiscountCode> discountCodes = [];
  List<GradualDiscount> gradualDiscounts = [];
  DiscountCode? appliedCode;

  List<CartItem> cart = [];
  Set<int> wishlistIds = {};
  Customer? customer;
  List<StoreOrder> customerOrders = [];
  List<PointsTransaction> pointsTransactions = [];

  String selectedCategory = 'all';
  String searchQuery = '';
  bool isLoadingInitial = false;
  bool isLoadingMore = false;
  bool isSearching = false;
  bool hasMore = true;
  int _page = 1;
  String? errorMessage;

  int get cartCount => cart.fold(0, (sum, item) => sum + item.qty);
  double get cartSubtotal => cart.fold(0.0, (sum, item) => sum + item.lineTotal);
  double get shippingCost => insideSanaa
      ? AppConfig.shippingInsideSanaa
      : AppConfig.shippingOutsideSanaa;

  GradualDiscount? get nextGradualTier {
    final sub = cartSubtotal;
    final sorted = [...gradualDiscounts]
      ..sort((a, b) => a.minAmount.compareTo(b.minAmount));
    for (final tier in sorted) {
      if (sub < tier.minAmount) return tier;
    }
    return null;
  }

  double get gradualDiscountValue {
    final sub = cartSubtotal;
    double best = 0;
    for (final tier in gradualDiscounts) {
      if (sub >= tier.minAmount) {
        final d = tier.discountAmount > 0
            ? tier.discountAmount
            : (sub * tier.discountPercent / 100.0);
        if (d > best) best = d;
      }
    }
    return best;
  }

  double get codeDiscountValue {
    final code = appliedCode;
    if (code == null) return 0;
    final sub = cartSubtotal;
    if (code.discountAmount > 0) return code.discountAmount;
    return sub * code.discountPercent / 100.0;
  }

  double get totalDiscount {
    final total = gradualDiscountValue + codeDiscountValue;
    return total > cartSubtotal ? cartSubtotal : total;
  }

  /// التوفير الناتج من خصومات المنتجات نفسها (السعر الأصلي - السعر الحالي)
  double get productDiscountsSavings =>
      cart.fold(0.0, (sum, item) => sum + item.lineSavings);

  /// إجمالي التوفير المتوقع في السلة (خصومات المنتجات + الخصم التلقائي التدريجي)
  double get totalExpectedSavings => productDiscountsSavings + totalDiscount;

  double calculateGrandTotal({bool? insideSanaaOverride}) {
    final useInside = insideSanaaOverride ?? insideSanaa;
    final shipping = useInside
        ? AppConfig.shippingInsideSanaa
        : AppConfig.shippingOutsideSanaa;
    final net = cartSubtotal - totalDiscount;
    return (net < 0 ? 0 : net) + shipping;
  }

  String formatPrice(double baseYer) => currency.format(baseYer);

  Future<void> setShippingRegion(bool isInsideSanaa) async {
    insideSanaa = isInsideSanaa;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('insideSanaa', insideSanaa);
  }

  Future<void> toggleDarkMode() async {
    isDarkMode = !isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', isDarkMode);
  }

  /// يضمن جلب كامل تفاصيل المنتج (المقاسات والألوان والصور) خصوصاً عند الفتح من البحث
  Future<Product> ensureFullProduct(Product product) async {
    if (product.sizes.isNotEmpty) {
      _fullProductCache[product.id] = product;
      return product;
    }
    final cached = _fullProductCache[product.id];
    if (cached != null) return cached;

    for (final p in products) {
      if (p.id == product.id && p.sizes.isNotEmpty) {
        _fullProductCache[product.id] = p;
        return p;
      }
    }

    final fetched = await api.fetchProductById(product.id);
    if (fetched != null) {
      _fullProductCache[product.id] = fetched;
      return fetched;
    }
    return product;
  }

  Future<void> initialize() async {
    isLoadingInitial = true;
    errorMessage = null;
    notifyListeners();

    await _loadPersistedLocalState();
    await Future.wait([
      refreshProducts(),
      _loadMeta(),
    ]);

    if (customer != null) {
      await refreshCustomerAccount();
    }

    isLoadingInitial = false;
    notifyListeners();
  }

  Future<void> _loadMeta() async {
    try {
      final results = await Future.wait([
        api.fetchCategories(),
        api.fetchFeaturedConfig(),
        api.fetchDiscounts(),
      ]);
      categories = results[0] as List<CategoryItem>;
      featuredSections = results[1] as List<FeaturedSectionConfig>;
      final discounts = results[2]
          as ({List<DiscountCode> codes, List<GradualDiscount> gradual});
      discountCodes = discounts.codes;
      gradualDiscounts = discounts.gradual;

      for (final section in featuredSections) {
        if (section.type == 'category' && section.value.isNotEmpty) {
          final items = await api.fetchProducts(
            page: 1,
            limit: 10,
            category: section.value,
          );
          if (items.isNotEmpty) {
            featuredProducts[section.title] = items;
            for (final p in items) {
              if (p.sizes.isNotEmpty) _fullProductCache[p.id] = p;
            }
          }
        }
      }
    } catch (_) {}
  }

  Future<void> refreshProducts({String? category}) async {
    if (category != null) {
      selectedCategory = category;
    }
    _page = 1;
    hasMore = true;
    errorMessage = null;
    notifyListeners();

    try {
      final fetched = await api.fetchProducts(
        page: 1,
        limit: 24,
        category: selectedCategory,
      );
      products = fetched;
      for (final p in fetched) {
        if (p.sizes.isNotEmpty) _fullProductCache[p.id] = p;
      }
      hasMore = fetched.length >= 24;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> loadMoreProducts() async {
    if (isLoadingMore || !hasMore || searchQuery.isNotEmpty) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final fetched = await api.fetchProducts(
        page: nextPage,
        limit: 24,
        category: selectedCategory,
      );
      if (fetched.isEmpty) {
        hasMore = false;
      } else {
        _page = nextPage;
        final existingIds = products.map((p) => p.id).toSet();
        products.addAll(fetched.where((p) => !existingIds.contains(p.id)));
        for (final p in fetched) {
          if (p.sizes.isNotEmpty) _fullProductCache[p.id] = p;
        }
        hasMore = fetched.length >= 24;
      }
    } catch (_) {}

    isLoadingMore = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    searchQuery = query.trim();
    if (searchQuery.length < 2) {
      searchResults = [];
      isSearching = false;
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();
    try {
      final raw = await api.searchProducts(searchQuery);
      // دمج المقاسات المخزنة مؤقتاً إن وجدت، والباقي يُجلب تلقائياً عند الفتح أو الإضافة
      searchResults = raw.map((p) {
        if (p.sizes.isNotEmpty) {
          _fullProductCache[p.id] = p;
          return p;
        }
        return _fullProductCache[p.id] ?? p;
      }).toList();
    } catch (_) {
      searchResults = [];
    }
    isSearching = false;
    notifyListeners();
  }

  void clearSearch() {
    searchQuery = '';
    searchResults = [];
    isSearching = false;
    notifyListeners();
  }

  Future<void> setCurrency(StoreCurrency next) async {
    currency = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentCurrency', next.code);
  }

  void addToCart(Product product, {ProductSize? size, int qty = 1}) {
    final unitPrice = size != null && size.price > 0 ? size.price : product.price;
    final sizeName = size?.displayName ?? '';
    final itemImage =
        (size != null && size.image.isNotEmpty) ? size.image : product.image;
    final double? unitOriginalPrice =
        (product.originalPrice != null && product.originalPrice! > unitPrice)
            ? product.originalPrice
            : null;
    final candidate = CartItem(
      id: product.id,
      name: product.name,
      price: unitPrice,
      originalPrice: unitOriginalPrice,
      image: itemImage,
      sizeName: sizeName,
      qty: qty,
    );

    final idx = cart.indexWhere((item) => item.uniqueKey == candidate.uniqueKey);
    if (idx >= 0) {
      cart[idx].qty += qty;
    } else {
      cart.add(candidate);
    }
    _saveCart();
    notifyListeners();
  }

  void updateCartQty(String uniqueKey, int delta) {
    final idx = cart.indexWhere((item) => item.uniqueKey == uniqueKey);
    if (idx < 0) return;
    cart[idx].qty += delta;
    if (cart[idx].qty <= 0) {
      cart.removeAt(idx);
    }
    _saveCart();
    notifyListeners();
  }

  void removeFromCart(String uniqueKey) {
    cart.removeWhere((item) => item.uniqueKey == uniqueKey);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    appliedCode = null;
    _saveCart();
    notifyListeners();
  }

  bool applyDiscountCode(String rawCode) {
    final normalized = rawCode.trim().toUpperCase();
    for (final code in discountCodes) {
      if (code.code == normalized) {
        appliedCode = code;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void removeDiscountCode() {
    appliedCode = null;
    notifyListeners();
  }

  bool isWishlisted(int productId) => wishlistIds.contains(productId);

  void toggleWishlist(int productId) {
    if (wishlistIds.contains(productId)) {
      wishlistIds.remove(productId);
    } else {
      wishlistIds.add(productId);
    }
    _saveWishlist();
    notifyListeners();
  }

  List<Product> get wishlistedProducts =>
      products.where((p) => wishlistIds.contains(p.id)).toList();

  Future<bool> loginByPhone(String phone) async {
    final found = await api.login(phone);
    if (found == null) return false;
    customer = found;
    await _saveCustomer();
    await refreshCustomerAccount();
    notifyListeners();
    return true;
  }

  Future<void> registerCustomer({
    required String name,
    required String phone,
    String whatsapp = '',
    String address = '',
    String referredByCode = '',
  }) async {
    final created = await api.register(
      name: name,
      phone: phone,
      whatsapp: whatsapp,
      address: address,
      referredByCode: referredByCode,
    );
    customer = created;
    await _saveCustomer();
    await refreshCustomerAccount();
    notifyListeners();
  }

  Future<void> updateCustomerProfile({
    required String name,
    required String phone,
    required String whatsapp,
    required String address,
  }) async {
    final current = customer;
    if (current == null) return;
    await api.updateProfile(
      id: current.id,
      name: name,
      phone: phone,
      whatsapp: whatsapp,
      address: address,
    );
    customer = current.copyWith(
      name: name,
      phone: phone,
      whatsapp: whatsapp,
      address: address,
    );
    await _saveCustomer();
    notifyListeners();
  }

  Future<void> refreshCustomerAccount() async {
    final current = customer;
    if (current == null) return;
    try {
      final results = await Future.wait([
        api.fetchCustomerOrders(current.id),
        api.fetchCustomerPoints(current.id),
        api.fetchPointsTransactions(current.id),
      ]);
      customerOrders = results[0] as List<StoreOrder>;
      final pts = results[1]
          as ({int points, int pendingPoints, String referralCode})?;
      if (pts != null) {
        customer = current.copyWith(
          points: pts.points,
          pendingPoints: pts.pendingPoints,
          referralCode: pts.referralCode,
        );
        await _saveCustomer();
      }
      pointsTransactions = results[2] as List<PointsTransaction>;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    customer = null;
    customerOrders = [];
    pointsTransactions = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customerData');
    notifyListeners();
  }

  Future<void> _loadPersistedLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('darkMode') ?? false;
    insideSanaa = prefs.getBool('insideSanaa') ?? true;
    currency = StoreCurrencyX.fromCode(prefs.getString('currentCurrency'));

    final rawCart = prefs.getString('cart');
    if (rawCart != null && rawCart.isNotEmpty) {
      try {
        final list = jsonDecode(rawCart) as List;
        cart = list
            .whereType<Map<String, dynamic>>()
            .map(CartItem.fromJson)
            .toList();
      } catch (_) {}
    }

    final rawWishlist = prefs.getStringList('wishlist') ?? [];
    wishlistIds =
        rawWishlist.map((e) => int.tryParse(e)).whereType<int>().toSet();

    final rawCustomer = prefs.getString('customerData');
    if (rawCustomer != null && rawCustomer.isNotEmpty) {
      try {
        final map = jsonDecode(rawCustomer);
        if (map is Map<String, dynamic> && map['id'] != null) {
          customer = Customer.fromJson(map);
        }
      } catch (_) {}
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'cart',
      jsonEncode(cart.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'wishlist',
      wishlistIds.map((e) => e.toString()).toList(),
    );
  }

  Future<void> _saveCustomer() async {
    final prefs = await SharedPreferences.getInstance();
    if (customer != null) {
      await prefs.setString('customerData', jsonEncode(customer!.toJson()));
    }
  }
}
