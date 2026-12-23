import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bidi_safe_text.dart';
import '../widgets/cached_product_image.dart';
import '../widgets/price_text.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback? onShopNow;

  const CartScreen({super.key, this.onShopNow});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final nextTier = state.nextGradualTier;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expectedSavings = state.totalExpectedSavings;

    return Scaffold(
      appBar: AppBar(
        title: Text('سلة التسوق (${state.cartCount})'),
        actions: [
          if (state.cart.isNotEmpty)
            IconButton(
              tooltip: 'تفريغ السلة',
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () => state.clearCart(),
            ),
        ],
      ),
      body: state.cart.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined,
                        size: 72, color: LamasatColors.orange),
                    const SizedBox(height: 12),
                    const Text('سلة التسوق فارغة حالياً',
                        style: TextStyle(
                            fontSize: 16.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('تصفح أحدث المنتجات وأضف ما يعجبك هنا',
                        style: TextStyle(color: LamasatColors.mutedLight)),
                    if (onShopNow != null) ...[
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: LamasatColors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 13),
                        ),
                        onPressed: onShopNow,
                        icon: const Icon(Icons.shopping_bag_rounded),
                        label: const Text('تسوق الآن'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    children: [
                      if (nextTier != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LamasatFX.blueHeader,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.card_giftcard_rounded,
                                      color: LamasatColors.orangeLight,
                                      size: 18),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'أضف ',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13),
                                  ),
                                  PriceText(
                                    baseYer:
                                        nextTier.minAmount - state.cartSubtotal,
                                    currency: state.currency,
                                    style: const TextStyle(
                                      color: LamasatColors.orangeLight,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const Expanded(
                                    child: Text(
                                      ' لتحصل على خصم فوري!',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: (state.cartSubtotal /
                                          nextTier.minAmount)
                                      .clamp(0.0, 1.0),
                                  minHeight: 7,
                                  backgroundColor: Colors.white24,
                                  color: LamasatColors.orangeLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (expectedSavings > 0)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: LamasatColors.success.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: LamasatColors.success.withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.savings_rounded,
                                  color: LamasatColors.success, size: 22),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'التوفير المتوقع في هذا الطلب',
                                  style: TextStyle(
                                    color: LamasatColors.success,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              PriceText(
                                baseYer: expectedSavings,
                                currency: state.currency,
                                style: const TextStyle(
                                  color: LamasatColors.success,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ...state.cart.map((item) => Dismissible(
                            key: ValueKey(item.uniqueKey),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: LamasatColors.danger,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(Icons.delete_rounded,
                                  color: Colors.white),
                            ),
                            onDismissed: (_) =>
                                state.removeFromCart(item.uniqueKey),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: item.image.isNotEmpty
                                          ? CachedProductImage(
                                              imageUrl: item.image,
                                              width: 68,
                                              height: 68,
                                              fit: BoxFit.cover,
                                            )
                                          : const SizedBox(
                                              width: 68,
                                              height: 68,
                                              child: Center(
                                                child: LamasatLogoLoader(
                                                  size: 36,
                                                  animate: false,
                                                  opacity: 0.28,
                                                ),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          BidiSafeText(
                                            item.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          if (item.sizeName.isNotEmpty) ...[
                                            const SizedBox(height: 3),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: LamasatColors.orange
                                                    .withOpacity(0.12),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: BidiSafeText(
                                                item.sizeName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 11.2,
                                                  fontWeight: FontWeight.w700,
                                                  color: LamasatColors.orange,
                                                ),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 8,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              PriceText(
                                                baseYer: item.lineTotal,
                                                currency: state.currency,
                                                style: TextStyle(
                                                  color: isDark
                                                      ? LamasatColors
                                                          .orangeLight
                                                      : LamasatColors.blue,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              if (item.hasDiscount)
                                                PriceText(
                                                  baseYer: item.originalPrice! *
                                                      item.qty,
                                                  currency: state.currency,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: isDark
                                                        ? const Color(0xFFF87171)
                                                        : LamasatColors.danger,
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                    decorationColor: isDark
                                                        ? const Color(0xFFF87171)
                                                        : LamasatColors.danger,
                                                    decorationThickness: 2.0,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons
                                              .remove_circle_outline_rounded),
                                          onPressed: () => state.updateCartQty(
                                              item.uniqueKey, -1),
                                        ),
                                        Text('${item.qty}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900)),
                                        IconButton(
                                          icon: const Icon(
                                              Icons.add_circle_outline_rounded),
                                          onPressed: () => state.updateCartQty(
                                              item.uniqueKey, 1),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )),
                      const SizedBox(height: 6),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text('منطقة التوصيل',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(
                                      value: true, label: Text('داخل صنعاء')),
                                  ButtonSegment(
                                      value: false, label: Text('خارج صنعاء')),
                                ],
                                selected: {state.insideSanaa},
                                onSelectionChanged: (v) =>
                                    state.setShippingRegion(v.first),
                              ),
                              const SizedBox(height: 16),
                              _CartPriceRow(
                                label: 'المجموع الفرعي',
                                baseYer: state.cartSubtotal,
                                currency: state.currency,
                              ),
                              if (state.gradualDiscountValue > 0)
                                _CartPriceRow(
                                  label: 'خصم المشتريات التلقائي',
                                  baseYer: state.gradualDiscountValue,
                                  currency: state.currency,
                                  prefix: '- ',
                                  valueColor: LamasatColors.success,
                                ),
                              if (expectedSavings > 0)
                                _CartPriceRow(
                                  label: 'التوفير المتوقع من العروض',
                                  baseYer: expectedSavings,
                                  currency: state.currency,
                                  valueColor: LamasatColors.success,
                                ),
                              _CartPriceRow(
                                label: 'رسوم التوصيل',
                                baseYer: state.shippingCost,
                                currency: state.currency,
                              ),
                              const Divider(height: 22),
                              _CartPriceRow(
                                label: 'الإجمالي النهائي',
                                baseYer: state.calculateGrandTotal(),
                                currency: state.currency,
                                isBold: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
                  decoration: BoxDecoration(
                    color: isDark ? LamasatColors.cardDark : Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? LamasatColors.borderDark
                            : LamasatColors.borderLight,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'الإجمالي للدفع',
                              style: TextStyle(
                                fontSize: 12,
                                color: LamasatColors.mutedLight,
                              ),
                            ),
                            PriceText(
                              baseYer: state.calculateGrandTotal(),
                              currency: state.currency,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: isDark
                                    ? LamasatColors.orangeLight
                                    : LamasatColors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: LamasatColors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 14),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('متابعة لإتمام الطلب'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartPriceRow extends StatelessWidget {
  final String label;
  final double baseYer;
  final StoreCurrency currency;
  final bool isBold;
  final Color? valueColor;
  final String prefix;

  const _CartPriceRow({
    required this.label,
    required this.baseYer,
    required this.currency,
    this.isBold = false,
    this.valueColor,
    this.prefix = '',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
              fontSize: isBold ? 16 : 14,
            ),
          ),
          PriceText(
            baseYer: baseYer,
            currency: currency,
            prefix: prefix,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w800,
              fontSize: isBold ? 17 : 14,
              color: valueColor ?? (isBold ? LamasatColors.orange : null),
            ),
          ),
        ],
      ),
    );
  }
}
