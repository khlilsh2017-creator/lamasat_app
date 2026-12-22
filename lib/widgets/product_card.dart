import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final wished = state.isWishlisted(product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? LamasatColors.cardDark : LamasatColors.cardLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: LamasatColors.gold.withOpacity(isDark ? 0.2 : 0.25),
        ),
        boxShadow: LamasatFX.softShadow(isDark),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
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
                    tag: 'product_${product.id}',
                    child: Container(
                      color: isDark
                          ? const Color(0xFF0C152B)
                          : const Color(0xFFF7F8FC),
                      child: product.image.isNotEmpty
                          ? Image.network(
                              product.image,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, progress) {
                                if (progress == null) return child;
                                return Center(
                                  child: Icon(
                                    Icons.image_outlined,
                                    size: 32,
                                    color: LamasatColors.gold.withOpacity(0.4),
                                  ),
                                );
                              },
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported_outlined,
                                size: 36,
                                color: LamasatColors.mutedLight,
                              ),
                            )
                          : const Icon(
                              Icons.shopping_bag_outlined,
                              size: 36,
                              color: LamasatColors.mutedLight,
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
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE11D48), Color(0xFFBE123C)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                            ),
                          ],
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
                              ? LamasatColors.navyDark.withOpacity(0.85)
                              : Colors.white.withOpacity(0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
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
                          color: LamasatColors.navy.withOpacity(0.86),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: LamasatColors.gold.withOpacity(0.5),
                          ),
                        ),
                        child: Text(
                          '${product.sizes.length} خيارات',
                          style: const TextStyle(
                            color: LamasatColors.goldLight,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (product.outOfStock)
                    Container(
                      color: Colors.black.withOpacity(0.52),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: LamasatColors.navyDark.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: LamasatColors.gold),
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
                  Text(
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
                            Text(
                              state.formatPrice(product.price),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: isDark
                                    ? LamasatColors.goldLight
                                    : LamasatColors.navy,
                              ),
                            ),
                            if (product.hasDiscount)
                              Text(
                                state.formatPrice(product.originalPrice!),
                                style: const TextStyle(
                                  fontSize: 10.8,
                                  color: LamasatColors.mutedLight,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!product.outOfStock)
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (product.sizes.isNotEmpty) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: product),
                                ),
                              );
                            } else {
                              state.addToCart(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: LamasatColors.navy,
                                  content: Text(
                                    'تمت إضافة "${product.name}" إلى السلة',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LamasatFX.goldAccent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: LamasatFX.goldGlow(),
                            ),
                            child: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 17,
                              color: LamasatColors.navyDark,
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
    final base = isDark ? const Color(0xFF1A294B) : const Color(0xFFE6EAF2);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? LamasatColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Container(color: base)),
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
