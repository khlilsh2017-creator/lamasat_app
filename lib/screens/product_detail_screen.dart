import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bidi_safe_text.dart';
import '../widgets/cached_product_image.dart';
import '../widgets/price_text.dart';
import '../widgets/product_card.dart';
import '../widgets/variant_picker_sheet.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.heroTag,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _product;
  ProductSize? _selectedSize;
  int _qty = 1;
  int _currentImage = 0;
  bool _heroEnabled = true;
  bool _loadingDetails = false;
  List<Product> _similar = [];
  final PageController _pageCtrl = PageController();
  final Map<String, double> _imageAspectRatios = {};

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    if (_product.sizes.isNotEmpty) {
      _selectedSize = _product.sizes.first;
    }
    _hydrateProduct();
    _loadSimilar();
    // تفعيل حركة Hero عند الدخول فقط وإيقافها بعد الاستقرار حتى يكون الرجوع سلساً بدون قفز
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted && _heroEnabled) {
        setState(() => _heroEnabled = false);
      }
    });
    _resolveGalleryAspectRatios(_product.galleryImages);
  }

  void _resolveGalleryAspectRatios(List<String> urls) {
    for (final url in urls) {
      if (url.isEmpty || _imageAspectRatios.containsKey(url)) continue;
      final provider = LamasatImageCache.providerFor(url);
      final stream = provider.resolve(ImageConfiguration.empty);
      late ImageStreamListener listener;
      listener = ImageStreamListener(
        (ImageInfo info, bool _) {
          final w = info.image.width.toDouble();
          final h = info.image.height.toDouble();
          if (w > 0 && h > 0 && mounted) {
            setState(() => _imageAspectRatios[url] = w / h);
          }
          stream.removeListener(listener);
        },
        onError: (_, __) {
          stream.removeListener(listener);
        },
      );
      stream.addListener(listener);
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  /// يجلب المقاسات والصور الكاملة إذا كان المنتج مفتوحاً من نتائج البحث
  Future<void> _hydrateProduct() async {
    if (_product.sizes.isNotEmpty) return;
    setState(() => _loadingDetails = true);
    try {
      final full =
          await context.read<StoreState>().ensureFullProduct(_product);
      if (mounted) {
        setState(() {
          _product = full;
          if (_selectedSize == null && full.sizes.isNotEmpty) {
            _selectedSize = full.sizes.first;
          }
          _loadingDetails = false;
        });
        _resolveGalleryAspectRatios(full.galleryImages);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDetails = false);
    }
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
          : _product.price;

  void _selectVariant(ProductSize variant) {
    setState(() => _selectedSize = variant);
    if (variant.image.isNotEmpty) {
      final imgs = _product.galleryImages;
      final idx = imgs.indexOf(variant.image);
      if (idx >= 0 && _pageCtrl.hasClients) {
        _pageCtrl.animateToPage(
          idx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
        setState(() => _currentImage = idx);
      }
    }
  }

  Future<void> _handleAddToCart(StoreState state) async {
    if (_product.sizes.isNotEmpty) {
      final chosen = await showVariantPickerSheet(
        context,
        _product,
        initialSize: _selectedSize,
        initialQty: 1,
      );
      if (chosen != null && mounted) {
        _selectVariant(chosen);
      }
      return;
    }

    state.addToCart(_product, size: _selectedSize, qty: _qty);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: LamasatColors.blue,
        content: Text('تمت إضافة المنتج إلى السلة بنجاح'),
      ),
    );
  }

  String get _productShareUrl => AppConfig.productShareUrl(_product.id);

  void _showShareSheet(StoreState state) {
    final shareText =
        'شاهد هذا المنتج من متجر ${AppConfig.storeName}:\n'
        '${_product.name}\n'
        'السعر: ${state.formatPrice(_effectivePrice)}\n'
        '$_productShareUrl';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? LamasatColors.cardDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(ctx).viewPadding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: LamasatColors.mutedLight.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'مشاركة المنتج',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LamasatColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final uri = Uri.parse(
                    'https://wa.me/?text=${Uri.encodeComponent(shareText)}');
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.chat_rounded),
              label: const Text('مشاركة عبر واتساب'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: shareText));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: LamasatColors.blue,
                    content: Text('تم نسخ رابط وتفاصيل المنتج بنجاح'),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('نسخ رابط وتفاصيل المنتج'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _orderViaWhatsApp(StoreState state) async {
    final hasSizes = _product.sizes.isNotEmpty;
    final orderQty = hasSizes ? 1 : _qty;
    final sizeText = _selectedSize != null
        ? '\nالمقاس/النوع: ${_selectedSize!.displayName}'
        : '';
    final msg = 'مرحباً متجر ${AppConfig.storeName}، أرغب بطلب المنتج:\n'
        '${_product.name}$sizeText\n'
        'الكمية: $orderQty\n'
        'السعر: ${state.formatPrice(_effectivePrice * orderQty)}\n'
        'رابط المنتج: $_productShareUrl';
    final uri = Uri.parse(
        'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent(msg)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final wished = state.isWishlisted(_product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imgs = _product.galleryImages;
    final hasVariantImages = _product.sizes.any((s) => s.image.isNotEmpty);
    final screenSize = MediaQuery.of(context).size;
    final currentUrl =
        (imgs.isNotEmpty && _currentImage < imgs.length) ? imgs[_currentImage] : '';
    final currentRatio = _imageAspectRatios[currentUrl] ?? 0.9;
    final dynamicGalleryHeight =
        (screenSize.width / currentRatio).clamp(280.0, screenSize.height * 0.70);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: dynamicGalleryHeight,
            pinned: true,
            backgroundColor: LamasatColors.blue,
            actions: [
              IconButton(
                tooltip: 'مشاركة المنتج',
                icon: const Icon(Icons.share_rounded, color: Colors.white),
                onPressed: () => _showShareSheet(state),
              ),
              IconButton(
                tooltip: 'المفضلة',
                icon: Icon(
                  wished ? Icons.favorite : Icons.favorite_border,
                  color: wished ? LamasatColors.danger : Colors.white,
                ),
                onPressed: () => state.toggleWishlist(_product.id),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: isDark ? const Color(0xFF0E1A30) : Colors.white,
                    child: imgs.isEmpty
                        ? const Center(child: LamasatLogoLoader(size: 80, animate: false, opacity: 0.28))
                        : PageView.builder(
                            controller: _pageCtrl,
                            itemCount: imgs.length,
                            onPageChanged: (i) =>
                                setState(() => _currentImage = i),
                            itemBuilder: (_, idx) {
                              final viewer = InteractiveViewer(
                                maxScale: 3.0,
                                child: CachedProductImage(
                                  imageUrl: imgs[idx],
                                  fit: BoxFit.contain,
                                  placeholder: const Center(
                                    child: LamasatLogoLoader(size: 72),
                                  ),
                                  errorWidget: const Center(
                                    child: LamasatLogoLoader(
                                      size: 72,
                                      animate: false,
                                      opacity: 0.28,
                                    ),
                                  ),
                                ),
                              );
                              if (idx == 0 && widget.heroTag != null) {
                                return HeroMode(
                                  enabled: _heroEnabled,
                                  child: Hero(
                                    tag: widget.heroTag!,
                                    child: viewer,
                                  ),
                                );
                              }
                              return viewer;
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (_product.category.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: LamasatColors.orange.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _product.category,
                            style: const TextStyle(
                              color: LamasatColors.orange,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (_product.hasDiscount)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: LamasatColors.danger,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'خصم ${_product.discountPercent}%',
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
                  BidiSafeText(
                    _product.name,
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
                        if (_product.hasDiscount) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE4E6),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: PriceText(
                              baseYer: _product.originalPrice!,
                              currency: state.currency,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: LamasatColors.danger,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: LamasatColors.danger,
                                decorationThickness: 2.2,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _product.outOfStock
                                ? LamasatColors.danger.withOpacity(0.28)
                                : LamasatColors.success.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _product.outOfStock ? 'غير متوفر' : 'متوفر',
                            style: TextStyle(
                              color: _product.outOfStock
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
                  if (_loadingDetails) ...[
                    const SizedBox(height: 14),
                    const LinearProgressIndicator(
                      color: LamasatColors.orange,
                      minHeight: 3,
                    ),
                  ],
                  if (_product.sizes.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Text(
                          'اختر المقاس / اللون / الخيار',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const Spacer(),
                        if (_selectedSize != null)
                          BidiSafeText(
                            _selectedSize!.displayName,
                            style: const TextStyle(
                              color: LamasatColors.orange,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (hasVariantImages)
                      SizedBox(
                        height: 118,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _product.sizes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) {
                            final s = _product.sizes[i];
                            final selected =
                                _selectedSize?.displayName == s.displayName &&
                                    _selectedSize?.image == s.image;
                            final thumb =
                                s.image.isNotEmpty ? s.image : _product.image;
                            return InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: s.outOfStock
                                  ? null
                                  : () => _selectVariant(s),
                              child: Opacity(
                                opacity: s.outOfStock ? 0.45 : 1,
                                child: Container(
                                  width: 96,
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? LamasatColors.blue.withOpacity(0.1)
                                        : (isDark
                                            ? LamasatColors.cardDark
                                            : Colors.white),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? LamasatColors.blue
                                          : (isDark
                                              ? LamasatColors.borderDark
                                              : LamasatColors.borderLight),
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: thumb.isNotEmpty
                                              ? CachedProductImage(
                                                  imageUrl: thumb,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorWidget: const Icon(
                                                      Icons.image_outlined),
                                                )
                                              : const Icon(
                                                  Icons.image_outlined),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      BidiSafeText(
                                        s.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? (isDark
                                                  ? LamasatColors.orangeLight
                                                  : LamasatColors.blue)
                                              : null,
                                        ),
                                      ),
                                      if (s.price > 0)
                                        PriceText(
                                          baseYer: s.price,
                                          currency: state.currency,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: LamasatColors.orange,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _product.sizes.map((s) {
                          final selected =
                              _selectedSize?.displayName == s.displayName;
                          return ChoiceChip(
                            label: s.price > 0
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      BidiSafeText('${s.displayName} • '),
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
                                : BidiSafeText(s.displayName),
                            selected: selected,
                            onSelected: s.outOfStock
                                ? null
                                : (_) => _selectVariant(s),
                          );
                        }).toList(),
                      ),
                  ],
                  if (_product.sizes.isEmpty) ...[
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
                                onPressed: _qty > 1
                                    ? () => setState(() => _qty--)
                                    : null,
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
                  ],
                  if (_product.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'تفاصيل ومواصفات المنتج',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: BidiSafeText(
                          _product.description,
                          style: const TextStyle(fontSize: 14, height: 1.65),
                        ),
                      ),
                    ),
                  ],
                  if (_similar.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const Text(
                      'منتجات مشابهة قد تعجبك',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 244,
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
                  onPressed: _product.outOfStock
                      ? null
                      : () => _handleAddToCart(state),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: _product.outOfStock
                      ? const Text('نفد من المخزون')
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_product.sizes.isNotEmpty
                                ? 'اختر وأضف • '
                                : 'أضف • '),
                            PriceText(
                              baseYer: _product.sizes.isNotEmpty
                                  ? _effectivePrice
                                  : _effectivePrice * _qty,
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
