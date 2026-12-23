import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/store_models.dart';

class StoreApiService {
  final http.Client _client;

  StoreApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Store-ID': AppConfig.storeId,
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('${AppConfig.workerUrl}$path')
        .replace(queryParameters: query);
  }

  Future<List<Product>> fetchProducts({
    int page = 1,
    int limit = 24,
    String? category,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'limit': '$limit',
    };
    if (category != null && category.isNotEmpty && category != 'all') {
      params['category'] = category;
    }

    final res = await _client
        .get(_uri('/products', params), headers: _headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('فشل تحميل المنتجات (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);
    final list = decoded is List
        ? decoded
        : (decoded is Map && decoded['items'] is List
            ? decoded['items'] as List
            : <dynamic>[]);

    return list
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .where((p) => !p.hidden)
        .toList();
  }

  /// جلب تفاصيل منتج كامل بالمعرّف (يشمل جميع المقاسات والألوان والصور حتى لنتائج البحث)
  Future<Product?> fetchProductById(int productId) async {
    try {
      final res = await _client
          .get(_uri('/products/$productId'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        return Product.fromJson(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<CategoryItem>> fetchCategories() async {
    final res = await _client
        .get(_uri('/categories'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(CategoryItem.fromJson)
        .where((c) => c.name.isNotEmpty)
        .toList();
  }

  Future<List<FeaturedSectionConfig>> fetchFeaturedConfig() async {
    final res = await _client
        .get(_uri('/featured-config'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) return [];
    final sections = <FeaturedSectionConfig>[];
    for (final key in ['section1', 'section2']) {
      final raw = decoded[key];
      if (raw is Map<String, dynamic>) {
        final cfg = FeaturedSectionConfig.fromJson(raw);
        if (cfg.enabled && cfg.value.isNotEmpty) sections.add(cfg);
      }
    }
    return sections;
  }

  Future<({List<DiscountCode> codes, List<GradualDiscount> gradual})>
      fetchDiscounts() async {
    final res = await _client
        .get(_uri('/discounts'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      return (codes: <DiscountCode>[], gradual: <GradualDiscount>[]);
    }
    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) {
      return (codes: <DiscountCode>[], gradual: <GradualDiscount>[]);
    }
    final codes = (decoded['codes'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(DiscountCode.fromJson)
        .toList();
    final gradual = (decoded['gradual'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(GradualDiscount.fromJson)
        .toList();
    return (codes: codes, gradual: gradual);
  }

  Future<List<Product>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return [];
    final res = await _client
        .get(_uri('/search', {'q': trimmed}), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .where((p) => !p.hidden)
        .toList();
  }

  Future<List<Product>> fetchSimilarProducts(int excludeProductId) async {
    final res = await _client
        .get(_uri('/similar-products', {'exclude': '$excludeProductId'}),
            headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  Future<int> createOrder({
    required String name,
    required String phone,
    required String whatsapp,
    required String address,
    required String region,
    required List<CartItem> items,
    required double total,
    String paymentMethod = 'cash',
    String paymentProof = '',
    int? customerId,
  }) async {
    final body = {
      'name': name,
      'phone': phone,
      'whatsapp': whatsapp,
      'address': address,
      'region': region,
      'items': items.map((e) => e.toOrderItemJson()).toList(),
      'total': total.round(),
      'payment_method': paymentMethod,
      'paymentProof': paymentProof,
      'customer_id': customerId,
    };

    final res = await _client
        .post(_uri('/orders'), headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 25));

    final decoded = jsonDecode(res.body);
    if ((res.statusCode == 200 || res.statusCode == 201) &&
        decoded is Map<String, dynamic> &&
        decoded['id'] != null) {
      return (decoded['id'] as num).toInt();
    }
    final err = decoded is Map ? decoded['error']?.toString() : null;
    throw Exception(err ?? 'تعذر إرسال الطلب، يرجى المحاولة مرة أخرى');
  }

  Future<List<StoreOrder>> fetchCustomerOrders(int customerId) async {
    final res = await _client
        .get(_uri('/orders-by-customer', {'customer_id': '$customerId'}),
            headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(StoreOrder.fromJson)
        .toList();
  }

  Future<Customer?> login(String phone) async {
    final res = await _client
        .post(
          _uri('/auth/login'),
          headers: _headers,
          body: jsonEncode({'phone': phone.trim()}),
        )
        .timeout(const Duration(seconds: 15));
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200 &&
        decoded is Map<String, dynamic> &&
        decoded['success'] == true &&
        decoded['customer'] is Map<String, dynamic>) {
      return Customer.fromJson(decoded['customer'] as Map<String, dynamic>);
    }
    return null;
  }

  Future<Customer> register({
    required String name,
    required String phone,
    String whatsapp = '',
    String address = '',
    String referredByCode = '',
  }) async {
    final res = await _client
        .post(
          _uri('/auth/register'),
          headers: _headers,
          body: jsonEncode({
            'name': name.trim(),
            'phone': phone.trim(),
            'whatsapp': whatsapp.trim(),
            'address': address.trim(),
            if (referredByCode.trim().isNotEmpty)
              'referred_by_code': referredByCode.trim(),
          }),
        )
        .timeout(const Duration(seconds: 15));
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200 &&
        decoded is Map<String, dynamic> &&
        decoded['success'] == true &&
        decoded['customer'] is Map<String, dynamic>) {
      return Customer.fromJson(decoded['customer'] as Map<String, dynamic>);
    }
    final err = decoded is Map ? decoded['error']?.toString() : null;
    throw Exception(err ?? 'تعذر إنشاء الحساب');
  }

  Future<void> updateProfile({
    required int id,
    required String name,
    required String phone,
    required String whatsapp,
    required String address,
  }) async {
    final res = await _client
        .post(
          _uri('/auth/update'),
          headers: _headers,
          body: jsonEncode({
            'id': id,
            'name': name.trim(),
            'phone': phone.trim(),
            'whatsapp': whatsapp.trim(),
            'address': address.trim(),
          }),
        )
        .timeout(const Duration(seconds: 15));
    final decoded = jsonDecode(res.body);
    if (res.statusCode != 200 ||
        decoded is! Map ||
        decoded['success'] != true) {
      final err = decoded is Map ? decoded['error']?.toString() : null;
      throw Exception(err ?? 'تعذر تحديث البيانات');
    }
  }

  Future<({int points, int pendingPoints, String referralCode})?>
      fetchCustomerPoints(int customerId) async {
    final res = await _client
        .get(_uri('/customer/points', {'customer_id': '$customerId'}),
            headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) return null;
    return (
      points: (decoded['points'] as num?)?.toInt() ?? 0,
      pendingPoints: (decoded['pending_points'] as num?)?.toInt() ?? 0,
      referralCode: (decoded['referral_code'] ?? '').toString(),
    );
  }

  Future<List<PointsTransaction>> fetchPointsTransactions(
      int customerId) async {
    final res = await _client
        .get(
            _uri('/customer/points-transactions',
                {'customer_id': '$customerId'}),
            headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PointsTransaction.fromJson)
        .toList();
  }
}
