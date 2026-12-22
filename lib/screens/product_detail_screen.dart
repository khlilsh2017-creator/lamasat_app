import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductSize? _selectedSize;
  int _qty = 1;
  List<Product> _similar = [];

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
    _loadSimilar();
  }

  Future<void> _loadSimilar() async {
    final items = await context
        .read<StoreState>()
        .api
        .fetchSimilarProducts(widget.product.id);
    if (mounted) {
      setState(() => _similar = items);
    }
  }

  double get _effectivePrice =>
      (_selectedSize != null && _selectedSize!.price > 0)
          ? _selectedSize!.price
          : widget.product.price;

  Future<void> _orderViaWhatsApp(StoreState state) async {
    final sizeText =
        _selectedSize != null ? '\nالمقاس/النوع: ${_selectedSize!.name}' : '';
    final msg = 'مرحباً متجر ${AppConfig.storeName}، أرغب بطلب المنتج:\n'
        '${widget.product.name}$sizeText\n'
        'الكمية: $_qty\n'
        'السعر: ${state.formatPrice(_effectivePrice * _qty)}';
    final uri = Uri.parse(
        'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent(msg)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final wished = state.isWishlisted(widget.product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(wished ? Icons.favorite : Icons.favorite_border),
            onPressed: () => state.toggleWishlist(widget.product.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          AspectRatio(
            aspectRatio: 1.05,
            child: Container(
              color: const Color(0xFFF1F5F9),
              child: widget.product.image.isNotEmpty
                  ? Image.network(
                      widget.product.image,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported_outlined,
                        size: 64,
                        color: AppTheme.textMuted,
                      ),
                    )
                  : const Icon(Icons.shopping_bag_outlined, size: 64),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.product.category.isNotEmpty)
                  Chip(
                    label: Text(widget.product.category),
                    backgroundColor: AppTheme.primary.withOpacity(0.08),
                    labelStyle: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      state.formatPrice(_effectivePrice),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primary,
                      ),
                    ),
                    if (widget.product.hasDiscount) ...[
                      const SizedBox(width: 10),
                      Text(
                        state.formatPrice(widget.product.originalPrice!),
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppTheme.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                if (widget.product.sizes.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'اختر المقاس / الخيار:',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.product.sizes.map((s) {
                      final selected = _selectedSize?.name == s.name;
                      return ChoiceChip(
                        label: Text(
                          s.price > 0
                              ? '${s.name} (${state.formatPrice(s.price)})'
                              : s.name,
                        ),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedSize = s),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'الكمية:',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    const SizedBox(width: 12),
                    IconButton.outlined(
                      onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        '$_qty',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: () => setState(() => _qty++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                if (widget.product.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'وصف المنتج',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.product.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
                if (_similar.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'منتجات مشابهة',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _similar.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => SizedBox(
                        width: 158,
                        child: ProductCard(product: _similar[i]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: widget.product.outOfStock
                      ? null
                      : () {
                          state.addToCart(
                            widget.product,
                            size: _selectedSize,
                            qty: _qty,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('تمت إضافة المنتج إلى السلة')),
                          );
                        },
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: Text(
                    widget.product.outOfStock
                        ? 'نفد من المخزون'
                        : 'أضف للسلة',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.success,
                    side: const BorderSide(color: AppTheme.success),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _orderViaWhatsApp(state),
                  icon: const Icon(Icons.chat_rounded, size: 18),
                  label: const Text('واتساب'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
