import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/price_text.dart';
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
  int _currentImage = 0;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imgs = widget.product.images;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: LamasatColors.blue,
            actions: [
              IconButton(
                icon: Icon(
                  wished ? Icons.favorite : Icons.favorite_border,
                  color: wished ? LamasatColors.danger : Colors.white,
                ),
                onPressed: () => state.toggleWishlist(widget.product.id),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: isDark ? const Color(0xFF0E1A30) : Colors.white,
                    child: imgs.isEmpty
                        ? const Icon(Icons.shopping_bag_outlined, size: 64)
                        : PageView.builder(
                            itemCount: imgs.length,
                            onPageChanged: (i) =>
                                setState(() => _currentImage = i),
                            itemBuilder: (_, idx) {
                              final viewer = InteractiveViewer(
                                maxScale: 3.0,
                                child: Image.network(
                                  imgs[idx],
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 64,
                                  ),
                                ),
                              );
                              return idx == 0
                                  ? Hero(
                                      tag: 'product_${widget.product.id}',
                                      child: viewer,
                                    )
                                  : viewer;
                            },
                          ),
                  ),
                  if (imgs.length > 1)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          imgs.length,
                          (i) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: _currentImage == i ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: _currentImage == i
                                  ? LamasatColors.orange
                                  : LamasatColors.blue.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (widget.product.category.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: LamasatColors.orange.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.product.category,
                            style: const TextStyle(
                              color: LamasatColors.orange,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (widget.product.hasDiscount)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: LamasatColors.danger,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'خصم ${widget.product.discountPercent}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LamasatFX.blueHeader,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'السعر الحالي',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11.5),
                            ),
                            PriceText(
                              baseYer: _effectivePrice,
                              currency: state.currency,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: LamasatColors.orangeLight,
                              ),
                            ),
                          ],
                        ),
                        if (widget.product.hasDiscount) ...[
                          const SizedBox(width: 14),
                          PriceText(
                            baseYer: widget.product.originalPrice!,
                            currency: state.currency,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white60,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: widget.product.outOfStock
                                ? LamasatColors.danger.withOpacity(0.28)
                                : LamasatColors.success.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.product.outOfStock ? 'غير متوفر' : 'متوفر',
                            style: TextStyle(
                              color: widget.product.outOfStock
                                  ? Colors.redAccent
                                  : Colors.greenAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.product.sizes.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'اختر المقاس / الخيار',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.product.sizes.map((s) {
                        final selected = _selectedSize?.name == s.name;
                        return ChoiceChip(
                          label: s.price > 0
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${s.name} • '),
                                    PriceText(
                                      baseYer: s.price,
                                      currency: state.currency,
                                      style: TextStyle(
                                        color: selected ? Colors.white : null,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(s.name),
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
                        'الكمية المطلوبة:',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? LamasatColors.borderDark
                                : LamasatColors.borderLight,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed:
                                  _qty > 1 ? () => setState(() => _qty--) : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                '$_qty',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => _qty++),
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (widget.product.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'تفاصيل ومواصفات المنتج',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          widget.product.description,
                          style: const TextStyle(fontSize: 14, height: 1.65),
                        ),
                      ),
                    ),
                  ],
                  if (_similar.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'منتجات مشابهة قد تعجبك',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 248,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _similar.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => SizedBox(
                          width: 162,
                          child: ProductCard(product: _similar[i]),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: isDark ? LamasatColors.cardDark : Colors.white,
            border: Border(
              top: BorderSide(
                color: isDark
                    ? LamasatColors.borderDark
                    : LamasatColors.borderLight,
              ),
            ),
            boxShadow: LamasatFX.softShadow(isDark),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamasatColors.blue,
                    foregroundColor: Colors.white,
                  ),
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
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: LamasatColors.blue,
                              content: Text('تمت إضافة المنتج إلى السلة بنجاح'),
                            ),
                          );
                        },
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: widget.product.outOfStock
                      ? const Text('نفد من المخزون')
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('أضف • '),
                            PriceText(
                              baseYer: _effectivePrice * _qty,
                              currency: state.currency,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamasatColors.success,
                    foregroundColor: Colors.white,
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
