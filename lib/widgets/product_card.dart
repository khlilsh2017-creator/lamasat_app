import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../screens/product_detail_screen.dart';
import 'bidi_safe_text.dart';
import 'cached_product_image.dart';
import 'price_text.dart';
import 'variant_picker_sheet.dart';

class ProductCard extends StatefulWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _loadingQuickAdd = false;

  Future<void> _handleQuickAdd(StoreState state) async {
    if (_loadingQuickAdd) return;
    setState(() => _loadingQuickAdd = true);
    try {
      final fullProduct = await state.ensureFullProduct(widget.product);
      if (!mounted) return;
      if (fullProduct.sizes.isNotEmpty) {
        await showVariantPickerSheet(context, fullProduct);
      } else {
        state.addToCart(fullProduct);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: LamasatColors.blue,
            content: Text(
              'تمت إضافة "${fullProduct.name}" إلى السلة',
              style: const TextStyle(color: Colors.white),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingQuickAdd = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final state = context.watch<StoreState>();
    final wished = state.isWishlisted(product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? LamasatColors.cardDark : LamasatColors.cardLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? LamasatColors.borderDark : LamasatColors.borderLight,
        ),
        boxShadow: LamasatFX.softShadow(isDark),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          final heroTag = 'product_${product.id}_${identityHashCode(this)}';
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                product: product,
                heroTag: heroTag,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'product_${product.id}_${identityHashCode(this)}',
                    child: Container(
                      color: isDark
                          ? const Color(0xFF0E1A30)
                          : const Color(0xFFF8FAFC),
                      child: product.image.isNotEmpty
                          ? CachedProductImage(
                              imageUrl: product.image,
                              fit: BoxFit.cover,
                            )
                          : const Center(
                              child: LamasatLogoLoader(
                                size: 46,
                                animate: false,
                                opacity: 0.28,
                              ),
                            ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: LamasatColors.danger,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'وفر ${product.discountPercent}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: GestureDetector(
                      onTap: () => state.toggleWishlist(product.id),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? LamasatColors.bgDark.withOpacity(0.85)
                              : Colors.white.withOpacity(0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          wished ? Icons.favorite : Icons.favorite_border,
                          size: 17,
                          color: wished
                              ? LamasatColors.danger
                              : LamasatColors.mutedLight,
                        ),
                      ),
                    ),
                  ),
                  if (product.sizes.isNotEmpty && !product.outOfStock)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: LamasatColors.blue.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${product.sizes.length} خيارات',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (product.outOfStock)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: LamasatColors.blueDark.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'نفد من المخزون',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BidiSafeText(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.8,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? LamasatColors.textDark
                          : LamasatColors.textLight,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PriceText(
                              baseYer: product.price,
                              currency: state.currency,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: isDark
                                    ? LamasatColors.orangeLight
                                    : LamasatColors.blue,
                              ),
                            ),
                            if (product.hasDiscount)
                              PriceText(
                                baseYer: product.originalPrice!,
                                currency: state.currency,
                                style: TextStyle(
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? const Color(0xFFF87171)
                                      : LamasatColors.danger,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: isDark
                                      ? const Color(0xFFF87171)
                                      : LamasatColors.danger,
                                  decorationThickness: 2.0,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!product.outOfStock)
                        InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: () => _handleQuickAdd(state),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LamasatFX.orangeAccent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: LamasatFX.orangeGlow(),
                            ),
                            child: _loadingQuickAdd
                                ? const SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.add_shopping_cart_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonProductCard extends StatelessWidget {
  const SkeletonProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1C2C4F) : const Color(0xFFE6ECF5);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? LamasatColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              color: base,
              child: const Center(child: LamasatLogoLoader(size: 46)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 12,
                  width: 90,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 14,
                  width: 65,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
