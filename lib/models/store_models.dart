import 'dart:convert';
import '../config/app_config.dart';

enum StoreCurrency { yer, yerNew, sar, usd }

extension StoreCurrencyX on StoreCurrency {
  String get code {
    switch (this) {
      case StoreCurrency.yer:
        return 'YER';
      case StoreCurrency.yerNew:
        return 'YER_NEW';
      case StoreCurrency.sar:
        return 'SAR';
      case StoreCurrency.usd:
        return 'USD';
    }
  }

  String get shortLabel {
    switch (this) {
      case StoreCurrency.yer:
        return 'ر.ي';
      case StoreCurrency.yerNew:
        return 'ر.ي جديد';
      case StoreCurrency.sar:
        return 'ر.س';
      case StoreCurrency.usd:
        return '\$';
    }
  }

  String get fullName {
    switch (this) {
      case StoreCurrency.yer:
        return 'ريال يمني (قديم)';
      case StoreCurrency.yerNew:
        return 'ريال يمني (جديد)';
      case StoreCurrency.sar:
        return 'ريال سعودي';
      case StoreCurrency.usd:
        return 'دولار أمريكي';
    }
  }

  static StoreCurrency fromCode(String? code) {
    switch (code) {
      case 'YER_NEW':
        return StoreCurrency.yerNew;
      case 'SAR':
        return StoreCurrency.sar;
      case 'USD':
        return StoreCurrency.usd;
      default:
        return StoreCurrency.yer;
    }
  }

  double convertFromBase(double baseYer) {
    switch (this) {
      case StoreCurrency.sar:
        return (baseYer / AppConfig.sarRate).ceilToDouble();
      case StoreCurrency.usd:
        return ((baseYer / AppConfig.usdRate) * 100).round() / 100.0;
      case StoreCurrency.yerNew:
        return (baseYer * AppConfig.yerNewMult).roundToDouble();
      case StoreCurrency.yer:
        return baseYer.roundToDouble();
    }
  }

  /// يعيد الرقم فقط بصيغة LTR نظيفة (مثلاً 1,500 أو 12,900)
  String formatNumberOnly(double baseYer) {
    final amount = convertFromBase(baseYer);
    if (this == StoreCurrency.usd) {
      return amount.toStringAsFixed(2);
    }
    return formatIntWithCommas(amount.round());
  }

  /// للاستخدام داخل الرسائل النصية (واتساب وغيرها)
  String format(double baseYer) {
    return '${formatNumberOnly(baseYer)} $shortLabel';
  }

  static String formatIntWithCommas(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buf.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(',');
      }
    }
    return negative ? '-${buf.toString()}' : buf.toString();
  }
}

class ProductSize {
  final String name;
  final String label;
  final double price;
  final String image;
  final String color;
  final String type;
  final bool outOfStock;

  const ProductSize({
    required this.name,
    this.label = '',
    required this.price,
    this.image = '',
    this.color = '',
    this.type = '',
    this.outOfStock = false,
  });

  String get displayName {
    if (label.trim().isNotEmpty) return label.trim();
    if (name.trim().isNotEmpty) return name.trim();
    final parts = <String>[
      if (type.trim().isNotEmpty) type.trim(),
      if (color.trim().isNotEmpty) color.trim(),
    ];
    return parts.join(' - ');
  }

  bool get hasImage => image.trim().isNotEmpty;

  factory ProductSize.fromJson(Map<String, dynamic> json) {
    final rawName =
        (json['name'] ?? json['size'] ?? json['label'] ?? '').toString().trim();
    final rawLabel =
        (json['label'] ?? json['name'] ?? json['size'] ?? '').toString().trim();
    return ProductSize(
      name: rawName,
      label: rawLabel,
      price: _toDouble(json['price']),
      image: _normalizeSingleImageUrl(json['image']),
      color: (json['color'] ?? '').toString().trim(),
      type: (json['type'] ?? '').toString().trim(),
      outOfStock: json['out_of_stock'] == true || json['out_of_stock'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'label': label,
        'price': price,
        'image': image,
        'color': color,
        'type': type,
        'out_of_stock': outOfStock,
      };
}

class Product {
  final int id;
  final String name;
  final double price;
  final double? originalPrice;
  final String description;
  final String category;
  final String image;
  final List<String> images;
  final List<ProductSize> sizes;
  final bool hidden;
  final bool outOfStock;
  final int? groupId;
  final String? slug;
  final int stockQuantity;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.description,
    required this.category,
    required this.image,
    this.images = const [],
    this.sizes = const [],
    this.hidden = false,
    this.outOfStock = false,
    this.groupId,
    this.slug,
    this.stockQuantity = 0,
  });

  bool get hasDiscount =>
      originalPrice != null && originalPrice! > price && price > 0;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  /// قائمة جميع الصور (صور المنتج الأساسية + صور المقاسات/الألوان دون تكرار)
  List<String> get galleryImages {
    final result = <String>[];
    for (final url in images) {
      if (url.isNotEmpty && !result.contains(url)) {
        result.add(url);
      }
    }
    if (result.isEmpty && image.isNotEmpty) {
      result.add(image);
    }
    for (final s in sizes) {
      if (s.image.isNotEmpty && !result.contains(s.image)) {
        result.add(s.image);
      }
    }
    return result;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawSizes = json['sizes'];
    final parsedSizes = <ProductSize>[];
    if (rawSizes is List) {
      for (final item in rawSizes) {
        if (item is Map<String, dynamic>) {
          final size = ProductSize.fromJson(item);
          if (size.displayName.isNotEmpty) parsedSizes.add(size);
        }
      }
    } else if (rawSizes is String && rawSizes.trim().startsWith('[')) {
      try {
        final decoded = jsonDecode(rawSizes);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final size = ProductSize.fromJson(item);
              if (size.displayName.isNotEmpty) parsedSizes.add(size);
            }
          }
        }
      } catch (_) {}
    }

    final parsedImages = _parseImages(json['image']);

    return Product(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      price: _toDouble(json['price']),
      originalPrice: json['original_price'] != null
          ? _toDouble(json['original_price'])
          : null,
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      image: parsedImages.isNotEmpty ? parsedImages.first : '',
      images: parsedImages,
      sizes: parsedSizes,
      hidden: json['hidden'] == true || json['hidden'] == 1,
      outOfStock: json['out_of_stock'] == true || json['out_of_stock'] == 1,
      groupId: json['group_id'] != null ? _toInt(json['group_id']) : null,
      slug: json['slug']?.toString(),
      stockQuantity: _toInt(json['stock_quantity']),
    );
  }
}

class CategoryItem {
  final int? id;
  final String name;

  const CategoryItem({this.id, required this.name});

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: json['id'] != null ? _toInt(json['id']) : null,
      name: (json['name'] ?? '').toString(),
    );
  }
}

class FeaturedSectionConfig {
  final String title;
  final String type;
  final String value;
  final bool enabled;

  const FeaturedSectionConfig({
    required this.title,
    required this.type,
    required this.value,
    required this.enabled,
  });

  factory FeaturedSectionConfig.fromJson(Map<String, dynamic> json) {
    return FeaturedSectionConfig(
      title: (json['title'] ?? '').toString(),
      type: (json['type'] ?? 'category').toString(),
      value: (json['value'] ?? '').toString(),
      enabled: json['enabled'] != false,
    );
  }
}

class DiscountCode {
  final String code;
  final double discountPercent;
  final double discountAmount;

  const DiscountCode({
    required this.code,
    this.discountPercent = 0,
    this.discountAmount = 0,
  });

  factory DiscountCode.fromJson(Map<String, dynamic> json) {
    return DiscountCode(
      code: (json['code'] ?? '').toString().trim().toUpperCase(),
      discountPercent: _toDouble(json['discount_percent'] ?? json['percent']),
      discountAmount: _toDouble(json['discount_amount'] ?? json['amount']),
    );
  }
}

class GradualDiscount {
  final double minAmount;
  final double discountPercent;
  final double discountAmount;

  const GradualDiscount({
    required this.minAmount,
    this.discountPercent = 0,
    this.discountAmount = 0,
  });

  factory GradualDiscount.fromJson(Map<String, dynamic> json) {
    return GradualDiscount(
      minAmount: _toDouble(json['min_amount']),
      discountPercent: _toDouble(json['discount_percent'] ?? json['percent']),
      discountAmount: _toDouble(json['discount_amount'] ?? json['amount']),
    );
  }
}

class CartItem {
  final int id;
  final String name;
  final double price;
  final double? originalPrice;
  final String image;
  final String sizeName;
  int qty;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.image,
    this.sizeName = '',
    this.qty = 1,
  });

  String get uniqueKey =>
      image.isNotEmpty ? '${id}_${sizeName}_${image.hashCode}' : '${id}_$sizeName';

  double get lineTotal => price * qty;

  bool get hasDiscount =>
      originalPrice != null && originalPrice! > price && price > 0;

  double get lineSavings => hasDiscount ? (originalPrice! - price) * qty : 0.0;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      price: _toDouble(json['price']),
      originalPrice: json['originalPrice'] != null
          ? _toDouble(json['originalPrice'])
          : null,
      image: _normalizeSingleImageUrl(json['image']),
      sizeName: (json['sizeName'] ?? '').toString(),
      qty: _toInt(json['qty'], fallback: 1),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        if (originalPrice != null) 'originalPrice': originalPrice,
        'image': image,
        'sizeName': sizeName,
        'qty': qty,
      };

  Map<String, dynamic> toOrderItemJson() => {
        'id': id,
        'name': name,
        'qty': qty,
        'price': price,
        'sizeName': sizeName,
      };
}

class Customer {
  final int id;
  final String name;
  final String phone;
  final String whatsapp;
  final String address;
  final String referralCode;
  final int points;
  final int pendingPoints;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.whatsapp = '',
    this.address = '',
    this.referralCode = '',
    this.points = 0,
    this.pendingPoints = 0,
  });

  Customer copyWith({
    String? name,
    String? phone,
    String? whatsapp,
    String? address,
    int? points,
    int? pendingPoints,
    String? referralCode,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      address: address ?? this.address,
      referralCode: referralCode ?? this.referralCode,
      points: points ?? this.points,
      pendingPoints: pendingPoints ?? this.pendingPoints,
    );
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      whatsapp: (json['whatsapp'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      referralCode: (json['referral_code'] ?? '').toString(),
      points: _toInt(json['points']),
      pendingPoints: _toInt(json['pending_points']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'whatsapp': whatsapp,
        'address': address,
        'referral_code': referralCode,
        'points': points,
        'pending_points': pendingPoints,
      };
}

class StoreOrder {
  final int id;
  final String customerName;
  final String phone;
  final String address;
  final String region;
  final double totalAmount;
  final String status;
  final String paymentMethod;
  final String createdAt;
  final List<Map<String, dynamic>> items;

  const StoreOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.region,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    this.items = const [],
  });

  String get statusArabic {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'قيد المراجعة';
      case 'confirmed':
      case 'processing':
        return 'قيد التجهيز';
      case 'shipped':
      case 'delivering':
        return 'في الطريق إليك';
      case 'delivered':
      case 'completed':
        return 'تم التسليم';
      case 'cancelled':
      case 'canceled':
        return 'ملغي';
      default:
        return status;
    }
  }

  factory StoreOrder.fromJson(Map<String, dynamic> json) {
    final parsedItems = <Map<String, dynamic>>[];
    final rawItems = json['items'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) parsedItems.add(item);
      }
    } else if (rawItems is String && rawItems.trim().startsWith('[')) {
      try {
        final decoded = jsonDecode(rawItems);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) parsedItems.add(item);
          }
        }
      } catch (_) {}
    }

    return StoreOrder(
      id: _toInt(json['id']),
      customerName: (json['customer_name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      region: (json['region'] ?? '').toString(),
      totalAmount: _toDouble(json['total_amount']),
      status: (json['status'] ?? 'pending').toString(),
      paymentMethod: (json['payment_method'] ?? 'cash').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      items: parsedItems,
    );
  }
}

class PointsTransaction {
  final int points;
  final String reason;
  final String createdAt;

  const PointsTransaction({
    required this.points,
    required this.reason,
    required this.createdAt,
  });

  factory PointsTransaction.fromJson(Map<String, dynamic> json) {
    return PointsTransaction(
      points: _toInt(json['points']),
      reason: (json['reason'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double _toDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

String _normalizeSingleImageUrl(dynamic raw) {
  if (raw == null) return '';
  var s = raw.toString().trim();
  if (s.isEmpty) return '';
  if (s.startsWith('[') && s.endsWith(']')) {
    final list = _parseImages(s);
    return list.isNotEmpty ? list.first : '';
  }
  s = s.replaceAll(
    'pub-773ed84f528a4bdabc0f736bdcf4a6af.r2.dev',
    'cdn.ibnalmukhtar.com',
  );
  if (!s.startsWith('http')) {
    s = 'https://cdn.ibnalmukhtar.com/${s.startsWith('/') ? s.substring(1) : s}';
  }
  return s;
}

List<String> _parseImages(dynamic raw) {
  final urls = <String>[];
  void addClean(dynamic item) {
    if (item == null) return;
    var s = item.toString().trim();
    if (s.isEmpty) return;
    if (s.startsWith('[') && s.endsWith(']')) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is List) {
          for (final sub in decoded) {
            addClean(sub);
          }
          return;
        }
      } catch (_) {}
    }
    final normalized = _normalizeSingleImageUrl(s);
    if (normalized.isNotEmpty) {
      urls.add(normalized);
    }
  }

  if (raw is List) {
    for (final item in raw) {
      addClean(item);
    }
  } else {
    addClean(raw);
  }
  return urls;
}
