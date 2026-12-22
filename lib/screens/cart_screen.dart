import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _discountCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _insideSanaa = true;
  String _paymentMethod = 'cash';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final customer = context.read<StoreState>().customer;
    if (customer != null) {
      _nameCtrl.text = customer.name;
      _phoneCtrl.text = customer.phone;
      _whatsappCtrl.text = customer.whatsapp;
      _addressCtrl.text = customer.address;
    }
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitOrder(StoreState state) async {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال الاسم ورقم الهاتف والعنوان')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final total = state.calculateGrandTotal(insideSanaa: _insideSanaa);
      final orderId = await state.api.createOrder(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        whatsapp: _whatsappCtrl.text.trim().isNotEmpty
            ? _whatsappCtrl.text.trim()
            : _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        region: _insideSanaa ? 'inside_sanaa' : 'outside_sanaa',
        items: state.cart,
        total: total,
        paymentMethod: _paymentMethod,
        customerId: state.customer?.id,
      );

      final itemsSummary = state.cart
          .map((i) =>
              '- ${i.name}${i.sizeName.isNotEmpty ? " (${i.sizeName})" : ""} × ${i.qty}')
          .join('\n');
      final formattedTotal = state.formatPrice(total);

      state.clearCart();
      await state.refreshCustomerAccount();

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: LamasatColors.success),
              SizedBox(width: 8),
              Expanded(child: Text('تم استلام طلبك بنجاح')),
            ],
          ),
          content: Text('رقم الطلب: #$orderId\nالإجمالي: $formattedTotal'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LamasatColors.success,
              ),
              onPressed: () async {
                Navigator.pop(context);
                final msg =
                    'تأكيد طلب رقم #$orderId من تطبيق ${AppConfig.storeName}\n'
                    'الاسم: ${_nameCtrl.text.trim()}\n'
                    'العنوان: ${_addressCtrl.text.trim()}\n'
                    'المنتجات:\n$itemsSummary\n'
                    'الإجمالي: $formattedTotal';
                final uri = Uri.parse(
                    'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent(msg)}');
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: const Text('تأكيد عبر واتساب'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final nextTier = state.nextGradualTier;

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
                      size: 72, color: LamasatColors.gold),
                  SizedBox(height: 12),
                  Text('سلة التسوق فارغة حالياً',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text('تصفح أحدث المنتجات وأضف ما يعجبك هنا',
                      style: TextStyle(color: LamasatColors.mutedLight)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              children: [
                if (nextTier != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LamasatFX.navyHeader,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: LamasatColors.gold.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.card_giftcard_rounded,
                                color: LamasatColors.goldLight, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'أضف ${state.formatPrice(nextTier.minAmount - state.cartSubtotal)} لتحصل على خصم فوري!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (state.cartSubtotal / nextTier.minAmount)
                                .clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: Colors.white24,
                            color: LamasatColors.goldLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                      onDismissed: (_) => state.removeFromCart(item.uniqueKey),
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
                                        child: Icon(Icons.shopping_bag_outlined),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                    Text(
                                      state.formatPrice(item.lineTotal),
                                      style: const TextStyle(
                                        color: LamasatColors.gold,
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
                                    icon: const Icon(
                                        Icons.remove_circle_outline_rounded),
                                    onPressed: () =>
                                        state.updateCartQty(item.uniqueKey, -1),
                                  ),
                                  Text('${item.qty}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900)),
                                  IconButton(
                                    icon: const Icon(
                                        Icons.add_circle_outline_rounded),
                                    onPressed: () =>
                                        state.updateCartQty(item.uniqueKey, 1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    )),
                const SizedBox(height: 8),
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
                                  hintText: 'أدخل كود الخصم (إن وجد)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: LamasatColors.gold,
                                foregroundColor: LamasatColors.navyDark,
                              ),
                              onPressed: () {
                                final ok =
                                    state.applyDiscountCode(_discountCtrl.text);
                                ScaffoldMessenger.of(context).showSnackBar(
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
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                                value: true, label: Text('داخل صنعاء')),
                            ButtonSegment(
                                value: false, label: Text('خارج صنعاء')),
                          ],
                          selected: {_insideSanaa},
                          onSelectionChanged: (v) =>
                              setState(() => _insideSanaa = v.first),
                        ),
                        const SizedBox(height: 16),
                        _SummaryRow(
                            label: 'المجموع الفرعي',
                            value: state.formatPrice(state.cartSubtotal)),
                        if (state.totalDiscount > 0)
                          _SummaryRow(
                            label: 'الخصم المطبق',
                            value: '-${state.formatPrice(state.totalDiscount)}',
                            valueColor: LamasatColors.success,
                          ),
                        _SummaryRow(
                          label: 'رسوم التوصيل',
                          value: state.formatPrice(_insideSanaa
                              ? AppConfig.shippingInsideSanaa
                              : AppConfig.shippingOutsideSanaa),
                        ),
                        const Divider(height: 22),
                        _SummaryRow(
                          label: 'الإجمالي النهائي',
                          value: state.formatPrice(state.calculateGrandTotal(
                              insideSanaa: _insideSanaa)),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('بيانات التوصيل والدفع',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameCtrl,
                          decoration:
                              const InputDecoration(labelText: 'الاسم الكامل'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration:
                              const InputDecoration(labelText: 'رقم الهاتف'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _whatsappCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                              labelText: 'رقم الواتساب (اختياري)'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                              labelText: 'العنوان بالتفصيل'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _paymentMethod,
                          decoration:
                              const InputDecoration(labelText: 'طريقة الدفع'),
                          items: const [
                            DropdownMenuItem(
                                value: 'cash',
                                child: Text('الدفع عند الاستلام')),
                            DropdownMenuItem(
                                value: 'kuraimi',
                                child: Text('حوالة / الكريمي')),
                            DropdownMenuItem(
                                value: 'jawali',
                                child: Text('محفظة جوالي / كاش')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _paymentMethod = val);
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LamasatColors.navy,
                            foregroundColor: LamasatColors.goldLight,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed:
                              _submitting ? null : () => _submitOrder(state),
                          icon: _submitting
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: LamasatColors.goldLight),
                                )
                              : const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('تأكيد وإرسال الطلب الآن'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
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
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w800,
              fontSize: isBold ? 17 : 14,
              color: valueColor ?? (isBold ? LamasatColors.gold : null),
            ),
          ),
        ],
      ),
    );
  }
}
