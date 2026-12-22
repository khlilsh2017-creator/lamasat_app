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
          title: const Text('تم استلام طلبك بنجاح'),
          content: Text('رقم الطلب: #$orderId\nالإجمالي: $formattedTotal'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                final msg = 'تأكيد طلب رقم #$orderId من تطبيق ${AppConfig.storeName}\n'
                    'الاسم: ${_nameCtrl.text.trim()}\n'
                    'العنوان: ${_addressCtrl.text.trim()}\n'
                    'المنتجات:\n$itemsSummary\n'
                    'الإجمالي: $formattedTotal';
                final uri = Uri.parse(
                    'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent(msg)}');
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: const Text('إرسال للواتساب'),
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

    return Scaffold(
      appBar: AppBar(
        title: Text('سلة التسوق (${state.cartCount})'),
      ),
      body: state.cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 64, color: AppTheme.textMuted),
                  SizedBox(height: 10),
                  Text('سلة التسوق فارغة حالياً',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 15)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                ...state.cart.map((item) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: item.image.isNotEmpty
                              ? Image.network(item.image,
                                  width: 54, height: 54, fit: BoxFit.cover)
                              : const Icon(Icons.shopping_bag_outlined, size: 36),
                        ),
                        title: Text(item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.sizeName.isNotEmpty)
                              Text('المقاس: ${item.sizeName}',
                                  style: const TextStyle(fontSize: 12)),
                            Text(
                              state.formatPrice(item.lineTotal),
                              style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () =>
                                  state.updateCartQty(item.uniqueKey, -1),
                            ),
                            Text('${item.qty}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () =>
                                  state.updateCartQty(item.uniqueKey, 1),
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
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
                        const SizedBox(height: 14),
                        const Text('منطقة التوصيل',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('داخل صنعاء')),
                            ButtonSegment(
                                value: false, label: Text('خارج صنعاء')),
                          ],
                          selected: {_insideSanaa},
                          onSelectionChanged: (v) =>
                              setState(() => _insideSanaa = v.first),
                        ),
                        const SizedBox(height: 14),
                        _SummaryRow(
                            label: 'المجموع الفرعي',
                            value: state.formatPrice(state.cartSubtotal)),
                        if (state.totalDiscount > 0)
                          _SummaryRow(
                            label: 'الخصم',
                            value: '-${state.formatPrice(state.totalDiscount)}',
                            valueColor: AppTheme.success,
                          ),
                        _SummaryRow(
                          label: 'التوصيل',
                          value: state.formatPrice(_insideSanaa
                              ? AppConfig.shippingInsideSanaa
                              : AppConfig.shippingOutsideSanaa),
                        ),
                        const Divider(height: 20),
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
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('بيانات التوصيل والدفع',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(labelText: 'رقم الهاتف'),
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
                                value: 'cash', child: Text('الدفع عند الاستلام')),
                            DropdownMenuItem(
                                value: 'kuraimi', child: Text('حوالة / الكريمي')),
                            DropdownMenuItem(
                                value: 'jawali', child: Text('محفظة جوالي / كاش')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _paymentMethod = val);
                          },
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed:
                              _submitting ? null : () => _submitOrder(state),
                          child: _submitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('تأكيد وإرسال الطلب'),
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
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              fontSize: isBold ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              fontSize: isBold ? 16 : 14,
              color: valueColor ?? (isBold ? AppTheme.primary : AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
