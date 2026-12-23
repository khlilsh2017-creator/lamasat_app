import '../models/store_models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/price_text.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _discountCtrl = TextEditingController();

  @override
  void dispose() {
    _discountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final nextTier = state.nextGradualTier;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 72, color: LamasatColors.orange),
                  SizedBox(height: 12),
                  Text('سلة التسوق فارغة حالياً',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  SizedBox(height: 4),
                  Text('تصفح أحدث المنتجات وأضف ما يعجبك هنا',
                      style: TextStyle(color: LamasatColors.mutedLight)),
                ],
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
                          margin: const EdgeInsets.only(bottom: 14),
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
                                          ? Image.network(item.image,
                                              width: 64,
                                              height: 64,
                                              fit: BoxFit.cover)
                                          : const SizedBox(
                                              width: 64,
                                              height: 64,
                                              child: Icon(
                                                  Icons.shopping_bag_outlined),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          if (item.sizeName.isNotEmpty)
                                            Text(
                                              'المقاس: ${item.sizeName}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: LamasatColors.mutedLight,
                                              ),
                                            ),
                                          const SizedBox(height: 4),
                                          PriceText(
                                            baseYer: item.lineTotal,
                                            currency: state.currency,
                                            style: TextStyle(
                                              color: isDark
                                                  ? LamasatColors.orangeLight
                                                  : LamasatColors.blue,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14,
                                            ),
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
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _discountCtrl,
                                      decoration: const InputDecoration(
                                        hintText: 'كود الخصم (إن وجد)',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: LamasatColors.orange,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      final ok = state.applyDiscountCode(
                                          _discountCtrl.text);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(ok
                                              ? 'تم تطبيق كود الخصم بنجاح'
                                              : 'كود الخصم غير صالح'),
                                        ),
                                      );
                                    },
                                    child: const Text('تطبيق'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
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
                              if (state.totalDiscount > 0)
                                _CartPriceRow(
                                  label: 'الخصم المطبق',
                                  baseYer: state.totalDiscount,
                                  currency: state.currency,
                                  prefix: '- ',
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
