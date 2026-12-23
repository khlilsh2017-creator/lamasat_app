import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/price_text.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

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
      final total = state.calculateGrandTotal();
      final orderId = await state.api.createOrder(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        whatsapp: _whatsappCtrl.text.trim().isNotEmpty
            ? _whatsappCtrl.text.trim()
            : _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        region: state.insideSanaa ? 'inside_sanaa' : 'outside_sanaa',
        items: state.cart,
        total: total,
        paymentMethod: _paymentMethod,
        customerId: state.customer?.id,
      );

      final itemsSummary = state.cart
          .map((i) =>
              '- ${i.name}${i.sizeName.isNotEmpty ? " (${i.sizeName})" : ""} × ${i.qty}\n  ${AppConfig.productShareUrl(i.id)}')
          .join('\n');
      final formattedTotal = state.formatPrice(total);

      state.clearCart();
      await state.refreshCustomerAccount();

      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: LamasatColors.success, size: 28),
              SizedBox(width: 8),
              Expanded(child: Text('تم استلام طلبك بنجاح')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('رقم الطلب: #$orderId',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text('الإجمالي: '),
                  PriceText(
                    baseYer: total,
                    currency: state.currency,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: LamasatColors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'يمكنك إرسال تأكيد الطلب عبر واتساب لتسريع التوصيل.',
                style: TextStyle(fontSize: 12.5, color: LamasatColors.mutedLight),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('العودة للمتجر'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LamasatColors.success,
              ),
              onPressed: () async {
                Navigator.pop(context);
                Navigator.pop(context);
                final msg =
                    'تأكيد طلب رقم #$orderId من تطبيق ${AppConfig.storeName}\n'
                    'الاسم: ${_nameCtrl.text.trim()}\n'
                    'العنوان: ${_addressCtrl.text.trim()}\n'
                    'طريقة الدفع: $_paymentMethod\n'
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
    final total = state.calculateGrandTotal();

    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب والتوصيل')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.local_shipping_rounded,
                          color: LamasatColors.orange),
                      SizedBox(width: 8),
                      Text(
                        'بيانات المستلم والعنوان',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الكامل *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف *',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _whatsappCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الواتساب (اختياري)',
                      prefixIcon: Icon(Icons.chat_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'العنوان بالتفصيل (الحي / الشارع / معلم قريب) *',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.payments_rounded, color: LamasatColors.orange),
                      SizedBox(width: 8),
                      Text(
                        'طريقة الدفع',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _PaymentOptionTile(
                    title: 'الدفع عند الاستلام',
                    subtitle: 'ادفع نقداً عند وصول المندوب إلى باب منزلك',
                    icon: Icons.money_rounded,
                    selected: _paymentMethod == 'cash',
                    onTap: () => setState(() => _paymentMethod = 'cash'),
                  ),
                  const SizedBox(height: 8),
                  _PaymentOptionTile(
                    title: 'تحويل عبر بنك الكريمي',
                    subtitle: 'أرسل صورة الإيصال عبر واتساب بعد تأكيد الطلب',
                    icon: Icons.account_balance_rounded,
                    selected: _paymentMethod == 'kuraimi',
                    onTap: () => setState(() => _paymentMethod = 'kuraimi'),
                  ),
                  const SizedBox(height: 8),
                  _PaymentOptionTile(
                    title: 'محفظة جوالي / كاش',
                    subtitle: 'تحويل سريع عبر المحافظ الإلكترونية',
                    icon: Icons.account_balance_wallet_rounded,
                    selected: _paymentMethod == 'jawali',
                    onTap: () => setState(() => _paymentMethod = 'jawali'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'ملخص الطلب (${state.cartCount} منتجات)',
                    style: const TextStyle(
                        fontSize: 15.5, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('منطقة التوصيل'),
                      Text(
                        state.insideSanaa ? 'داخل صنعاء' : 'خارج صنعاء',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (state.totalExpectedSavings > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'التوفير المتوقع',
                          style: TextStyle(
                            color: LamasatColors.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        PriceText(
                          baseYer: state.totalExpectedSavings,
                          currency: state.currency,
                          style: const TextStyle(
                            color: LamasatColors.success,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الإجمالي النهائي',
                          style: TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 16)),
                      PriceText(
                        baseYer: total,
                        currency: state.currency,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: LamasatColors.orange,
                        ),
                      ),
                    ],
                  ),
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
            color: Theme.of(context).cardColor,
            border: Border(
              top: BorderSide(color: LamasatColors.borderLight),
            ),
          ),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: LamasatColors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: _submitting ? null : () => _submitOrder(state),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_rounded),
            label: const Text('تأكيد وإرسال الطلب الآن'),
          ),
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? LamasatColors.orange.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: selected
                ? LamasatColors.orange
                : LamasatColors.borderLight,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected
                    ? LamasatColors.orange
                    : LamasatColors.mutedLight),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: LamasatColors.mutedLight)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected
                  ? LamasatColors.orange
                  : LamasatColors.mutedLight,
            ),
          ],
        ),
      ),
    );
  }
}
