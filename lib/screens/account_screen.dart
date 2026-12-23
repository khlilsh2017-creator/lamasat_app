import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../services/notification_service.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bidi_safe_text.dart';
import '../widgets/price_text.dart';
import 'rewards_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _isRegisterMode = false;
  bool _loading = false;

  final _phoneCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _refCodeCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _nameCtrl.dispose();
    _whatsappCtrl.dispose();
    _addressCtrl.dispose();
    _refCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleAuth(StoreState state) async {
    setState(() => _loading = true);
    try {
      if (_isRegisterMode) {
        await state.registerCustomer(
          name: _nameCtrl.text,
          phone: _phoneCtrl.text,
          whatsapp: _whatsappCtrl.text,
          address: _addressCtrl.text,
          referredByCode: _refCodeCtrl.text,
        );
      } else {
        final ok = await state.loginByPhone(_phoneCtrl.text);
        if (!ok && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('الرقم غير مسجل، يمكنك إنشاء حساب جديد')),
          );
          setState(() => _isRegisterMode = true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showEditProfileDialog(BuildContext context, StoreState state) {
    final c = state.customer;
    if (c == null) return;
    final nameC = TextEditingController(text: c.name);
    final phoneC = TextEditingController(text: c.phone);
    final waC = TextEditingController(text: c.whatsapp);
    final addrC = TextEditingController(text: c.address);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تعديل بيانات الحساب'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameC,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل')),
              const SizedBox(height: 10),
              TextField(
                  controller: phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف')),
              const SizedBox(height: 10),
              TextField(
                  controller: waC,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الواتساب')),
              const SizedBox(height: 10),
              TextField(
                  controller: addrC,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'العنوان')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await state.updateCustomerProfile(
                  name: nameC.text,
                  phone: phoneC.text,
                  whatsapp: waC.text,
                  address: addrC.text,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تحديث بياناتك بنجاح')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text(e.toString().replaceFirst('Exception: ', ''))),
                  );
                }
              }
            },
            child: const Text('حفظ التعديلات'),
          ),
        ],
      ),
    );
  }

  /// واجهة منبثقة لعرض جميع الطلبات بدفعات من 10 طلبات مع زر عرض المزيد
  void _showAllOrdersModal(BuildContext context, StoreState state) {
    int visibleCount = 10;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final orders = state.customerOrders;
          final displayed = orders.take(visibleCount).toList();
          final remaining = orders.length - displayed.length;

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.85,
            decoration: BoxDecoration(
              color: isDark ? LamasatColors.bgDark : LamasatColors.bgLight,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: LamasatColors.mutedLight.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded,
                          color: LamasatColors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'جميع طلباتي (${orders.length})',
                          style: const TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: orders.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد طلبات مسجلة حتى الآن',
                            style: TextStyle(color: LamasatColors.mutedLight),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: displayed.length + (remaining > 0 ? 1 : 0),
                          itemBuilder: (_, idx) {
                            if (idx == displayed.length) {
                              final nextBatch =
                                  remaining > 10 ? 10 : remaining;
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    side: const BorderSide(
                                        color: LamasatColors.blue),
                                  ),
                                  onPressed: () => setModalState(
                                      () => visibleCount += 10),
                                  icon: const Icon(Icons.expand_more_rounded),
                                  label: Text(
                                      'عرض المزيد (+$nextBatch من أصل $remaining متبقية)'),
                                ),
                              );
                            }
                            return _buildOrderCard(displayed[idx], state);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(StoreOrder order, StoreState state) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: LamasatColors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.receipt_long_rounded,
              color: LamasatColors.blue),
        ),
        title: Text('طلب رقم #${order.id}',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${order.createdAt} • ${order.statusArabic}'),
        trailing: PriceText(
          baseYer: order.totalAmount,
          currency: state.currency,
          style: const TextStyle(
            color: LamasatColors.orange,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          const Divider(),
          ...order.items.map((it) {
            final sizeStr = (it['sizeName'] ?? '').toString().trim();
            final title = sizeStr.isNotEmpty
                ? '${it['name'] ?? ''} ($sizeStr) × ${it['qty'] ?? 1}'
                : '${it['name'] ?? ''} × ${it['qty'] ?? 1}';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: BidiSafeText(title, style: const TextStyle(fontSize: 13)),
                  ),
                  PriceText(
                    baseYer: ((it['price'] as num?) ?? 0).toDouble(),
                    currency: state.currency,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          }),
          if (order.address.isNotEmpty) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'العنوان: ${order.address}',
                style: const TextStyle(
                    fontSize: 12, color: LamasatColors.mutedLight),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openWhatsAppSupport() async {
    final uri = Uri.parse(
      'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent('مرحباً فريق ${AppConfig.storeName}، أحتاج مساعدة عبر التطبيق')}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildAppSettingsCard(BuildContext context, StoreState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tune_rounded, color: LamasatColors.blue),
                SizedBox(width: 8),
                Text(
                  'إعدادات التطبيق والأسعار والمنطقة',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const Divider(height: 20),

            // عملة العرض
            const Text(
              'عملة عرض الأسعار',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: StoreCurrency.values.map((c) {
                final selected = state.currency == c;
                return ChoiceChip(
                  label: Text('${c.shortLabel} • ${c.fullName}'),
                  selected: selected,
                  onSelected: (_) => state.setCurrency(c),
                );
              }).toList(),
            ),
            const Divider(height: 22),

            // منطقة التوصيل الافتراضية
            const Text(
              'منطقة التوصيل الافتراضية',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('داخل صنعاء ('),
                        PriceText(
                          baseYer: AppConfig.shippingInsideSanaa,
                          currency: state.currency,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: state.insideSanaa ? Colors.white : null,
                          ),
                        ),
                        const Text(')'),
                      ],
                    ),
                    selected: state.insideSanaa,
                    onSelected: (_) => state.setShippingRegion(true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('خارج صنعاء ('),
                        PriceText(
                          baseYer: AppConfig.shippingOutsideSanaa,
                          currency: state.currency,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: !state.insideSanaa ? Colors.white : null,
                          ),
                        ),
                        const Text(')'),
                      ],
                    ),
                    selected: !state.insideSanaa,
                    onSelected: (_) => state.setShippingRegion(false),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // الوضع الليلي
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: LamasatColors.orange,
              ),
              title: const Text('الوضع الليلي',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              subtitle: Text(
                isDark ? 'مفعل حالياً' : 'الوضع النهاري مفعل',
                style: const TextStyle(fontSize: 12),
              ),
              value: state.isDarkMode,
              onChanged: (_) => state.toggleDarkMode(),
            ),
            const Divider(height: 8),

            // إشعارات العروض والمنتجات الجديدة
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                NotificationService.isSubscribed
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_outlined,
                color: LamasatColors.blue,
              ),
              title: const Text('إشعارات العروض والمنتجات الجديدة',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              subtitle: Text(
                NotificationService.isSubscribed
                    ? 'مفعلة ومتصلة بسيرفر المتجر'
                    : 'اضغط لتفعيل إشعارات العروض والمنتجات',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () async {
                final ok = await NotificationService.initialize();
                if (!context.mounted) return;
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: ok ? 3 : 6),
                    backgroundColor:
                        ok ? LamasatColors.success : LamasatColors.orange,
                    content: Text(
                      ok
                          ? 'تم تفعيل الإشعارات بنجاح'
                          : 'النظام أوقف نافذة الإذن، اضغط لفتح إعدادات الإشعارات مباشرة',
                    ),
                    action: ok
                        ? null
                        : SnackBarAction(
                            label: 'فتح الإعدادات',
                            textColor: Colors.white,
                            onPressed: () {
                              NotificationService.openAppNotificationSettings();
                            },
                          ),
                  ),
                );
              },
            ),
            const Divider(height: 8),

            // خدمة العملاء
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.support_agent_rounded,
                  color: LamasatColors.success),
              title: const Text('تواصل مع خدمة العملاء (واتساب)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              subtitle: const Text('رد سريع للاستفسارات والطلبات',
                  style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: _openWhatsAppSupport,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final customer = state.customer;
    final latestThreeOrders = state.customerOrders.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي والإعدادات'),
        actions: [
          if (customer != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: 'تعديل البيانات',
              onPressed: () => _showEditProfileDialog(context, state),
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'تسجيل الخروج',
              onPressed: () => state.logout(),
            ),
          ],
        ],
      ),
      body: RefreshIndicator(
        color: LamasatColors.orange,
        onRefresh: () => state.refreshCustomerAccount(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            if (customer == null) ...[
              // بطاقة تسجيل الدخول / إنشاء الحساب
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isRegisterMode ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'سجل دخولك لمتابعة طلباتك والاستفادة من برنامج المكافآت',
                        style: TextStyle(
                            fontSize: 12.5, color: LamasatColors.mutedLight),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'رقم الهاتف'),
                      ),
                      if (_isRegisterMode) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: _nameCtrl,
                          decoration:
                              const InputDecoration(labelText: 'الاسم الكامل'),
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
                          decoration:
                              const InputDecoration(labelText: 'العنوان'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _refCodeCtrl,
                          decoration: const InputDecoration(
                              labelText: 'كود الدعوة (اختياري)'),
                        ),
                      ],
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: LamasatColors.orange,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _loading ? null : () => _handleAuth(state),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(_isRegisterMode ? 'إنشاء الحساب' : 'دخول'),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () =>
                            setState(() => _isRegisterMode = !_isRegisterMode),
                        child: Text(_isRegisterMode
                            ? 'لديك حساب بالفعل؟ تسجيل الدخول'
                            : 'عميل جديد؟ أنشئ حسابك الآن'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ] else ...[
              // بطاقة ملف العميل المختصرة
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LamasatFX.blueHeader,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: LamasatFX.softShadow(false),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person_rounded,
                          color: LamasatColors.blue, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            customer.phone,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12.5),
                          ),
                          if (customer.address.isNotEmpty)
                            Text(
                              customer.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11.5),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showEditProfileDialog(context, state),
                      icon: const Icon(Icons.edit_rounded, color: Colors.white),
                      tooltip: 'تعديل البيانات',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // زر الدخول إلى واجهة المكافآت المستقلة
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RewardsScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LamasatFX.orangeAccent,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: LamasatFX.orangeGlow(),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'المكافآت ونقاط الولاء',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Text(
                                  'رصيدك المتاح: ',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12.5),
                                ),
                                LtrNumberText(
                                  value: customer.points,
                                  suffix: 'ر.ي',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // إعدادات التطبيق والأسعار والمنطقة (متاحة دائماً)
            _buildAppSettingsCard(context, state),

            // قسم آخر 3 طلبات + زر عرض طلباتي المنبثق (10 لكل دفعة)
            if (customer != null) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    'آخر الطلبات (${state.customerOrders.length})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _showAllOrdersModal(context, state),
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text('عرض طلباتي'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (latestThreeOrders.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(22),
                    child: Text(
                      'لا توجد طلبات مسجلة حتى الآن',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: LamasatColors.mutedLight),
                    ),
                  ),
                )
              else ...[
                ...latestThreeOrders.map((o) => _buildOrderCard(o, state)),
                if (state.customerOrders.length > 3)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: LamasatColors.blue),
                      ),
                      onPressed: () => _showAllOrdersModal(context, state),
                      icon: const Icon(Icons.list_alt_rounded),
                      label: Text(
                        'عرض المزيد من الطلبات (${state.customerOrders.length})',
                      ),
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
