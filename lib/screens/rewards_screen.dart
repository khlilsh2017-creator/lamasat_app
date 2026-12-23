import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/price_text.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  bool _showMarketerGuide = false;

  void _showWithdrawDialog(BuildContext context, Customer customer) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? err;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'طلب استرداد رصيد النقاط',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('رصيدك الحالي: '),
                  LtrNumberText(
                    value: customer.points,
                    suffix: 'ر.ي',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: LamasatColors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'المبلغ المطلوب سحبه (الحد الأدنى 2,000 ر.ي)',
                  errorText: err,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [2000, 3000, 5000, 10000]
                    .map((amt) => ActionChip(
                          label: LtrNumberText(value: amt),
                          onPressed: () {
                            amountCtrl.text = '$amt';
                            setModalState(() => err = null);
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'بيانات التحويل (رقم الكريمي / جوالي / الاسم)',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LamasatColors.success,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final amt = int.tryParse(amountCtrl.text.trim()) ?? 0;
                  if (amt < AppConfig.minWithdrawPointsYer) {
                    setModalState(
                        () => err = 'الحد الأدنى للسحب هو 2,000 ريال يمني');
                    return;
                  }
                  if (amt > customer.points) {
                    setModalState(() => err = 'المبلغ أكبر من رصيدك المتاح');
                    return;
                  }
                  Navigator.pop(ctx);
                  final msg =
                      'طلب استرداد رصيد نقاط من تطبيق ${AppConfig.storeName}\n'
                      'الاسم: ${customer.name}\n'
                      'الهاتف: ${customer.phone}\n'
                      'المبلغ المطلوب: ${StoreCurrencyX.formatIntWithCommas(amt)} ر.ي\n'
                      'ملاحظة التحويل: ${noteCtrl.text.trim()}';
                  final uri = Uri.parse(
                    'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent(msg)}',
                  );
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.chat_rounded),
                label: const Text('إرسال طلب السحب عبر واتساب'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareReferralWhatsApp(Customer customer) async {
    final link = '${AppConfig.storeWebUrl}/?ref=${customer.referralCode}';
    final msg =
        'أنصحك بالتسوق من متجر ${AppConfig.storeName} للأدوات المنزلية والأجهزة الكهربائية!\n'
        'سجل عبر رابط الدعوة الخاص بي:\n$link\n'
        'أو استخدم كود الدعوة: ${customer.referralCode}';
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(msg)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final customer = state.customer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المكافآت ونقاط الولاء'),
      ),
      body: customer == null
          ? const Center(
              child: Text('يرجى تسجيل الدخول لعرض مكافآتك'),
            )
          : RefreshIndicator(
              color: LamasatColors.orange,
              onRefresh: () => state.refreshCustomerAccount(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  // بطاقة الرصيد والنقاط
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LamasatFX.vipCard,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: LamasatFX.softShadow(false),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.workspace_premium_rounded,
                                color: LamasatColors.orangeLight, size: 32),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'برنامج مكافآت لمسات منزلية',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    customer.name,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: LamasatColors.orange,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'نقطة = ريال',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.white24, height: 26),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('الرصيد المتاح للسحب',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                                LtrNumberText(
                                  value: customer.points,
                                  suffix: 'ر.ي',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('نقاط قيد التأكيد',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                                LtrNumberText(
                                  value: customer.pendingPoints,
                                  suffix: 'نقطة',
                                  style: const TextStyle(
                                    color: LamasatColors.orangeLight,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: LamasatColors.orange,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                _showWithdrawDialog(context, customer),
                            icon: const Icon(Icons.account_balance_wallet),
                            label: const Text(
                                'طلب استرداد الرصيد (الحد الأدنى 2,000 ر.ي)'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // رابط الدعوة والتسويق بالعمولة
                  if (customer.referralCode.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.share_rounded,
                                    color: LamasatColors.orange),
                                SizedBox(width: 8),
                                Text(
                                  'رابط دعوة الأصدقاء (عمولة 10%)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: LamasatColors.blue.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  '${AppConfig.storeWebUrl}/?ref=${customer.referralCode}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: LamasatColors.blue,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      final link =
                                          '${AppConfig.storeWebUrl}/?ref=${customer.referralCode}';
                                      Clipboard.setData(ClipboardData(
                                          text:
                                              'تسوق من متجر ${AppConfig.storeName} عبر رابطي:\n$link\nكود الدعوة: ${customer.referralCode}'));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('تم نسخ الرابط والرسالة')),
                                      );
                                    },
                                    icon: const Icon(Icons.copy, size: 17),
                                    label: const Text('نسخ الرابط'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: LamasatColors.success,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () =>
                                        _shareReferralWhatsApp(customer),
                                    icon: const Icon(Icons.chat_rounded,
                                        size: 17),
                                    label: const Text('مشاركة واتساب'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => setState(() =>
                                  _showMarketerGuide = !_showMarketerGuide),
                              icon: Icon(_showMarketerGuide
                                  ? Icons.keyboard_arrow_up
                                  : Icons.help_outline),
                              label: const Text('دليل المسوقين وكيفية الربح'),
                            ),
                            if (_showMarketerGuide)
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: LamasatColors.orange.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '1. شارك رابط الدعوة أو الكود مع أصدقائك.\n'
                                  '2. عند تسجيلهم وإتمام أي طلب، تحصل تلقائياً على 10% من قيمة الطلب كنقاط معلقة.\n'
                                  '3. فور تسليم الطلب تتحول النقاط إلى رصيد متاح يمكنك سحبه نقداً (من 2,000 ر.ي) أو استخدامه في مشترياتك.',
                                  style: TextStyle(fontSize: 12.5, height: 1.6),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // سجل معاملات النقاط
                  const Text(
                    'سجل حركات النقاط',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  if (state.pointsTransactions.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(22),
                        child: Text(
                          'لا توجد حركات نقاط مسجلة حتى الآن',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: LamasatColors.mutedLight),
                        ),
                      ),
                    )
                  else
                    ...state.pointsTransactions.map((tx) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              tx.points >= 0
                                  ? Icons.add_circle_rounded
                                  : Icons.remove_circle_rounded,
                              color: tx.points >= 0
                                  ? LamasatColors.success
                                  : LamasatColors.danger,
                            ),
                            title: Text(tx.reason,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5)),
                            subtitle: Text(tx.createdAt,
                                style: const TextStyle(fontSize: 11.5)),
                            trailing: LtrNumberText(
                              value: tx.points,
                              suffix: 'نقطة',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: tx.points >= 0
                                    ? LamasatColors.success
                                    : LamasatColors.danger,
                              ),
                            ),
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}
