import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final customer = state.customer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي'),
        actions: [
          if (customer != null)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'تسجيل الخروج',
              onPressed: () => state.logout(),
            ),
        ],
      ),
      body: customer == null
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isRegisterMode ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800),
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
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => setState(
                              () => _isRegisterMode = !_isRegisterMode),
                          child: Text(_isRegisterMode
                              ? 'لديك حساب بالفعل؟ تسجيل الدخول'
                              : 'عميل جديد؟ أنشئ حسابك الآن'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : RefreshIndicator(
              onRefresh: () => state.refreshCustomerAccount(),
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(customer.phone,
                              style:
                                  const TextStyle(color: AppTheme.textMuted)),
                          if (customer.address.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(customer.address,
                                style: const TextStyle(fontSize: 13)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    color: AppTheme.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('نقاط الولاء والإحالة',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('النقاط المتاحة',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                  Text('${customer.points}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('نقاط قيد التأكيد',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                  Text('${customer.pendingPoints}',
                                      style: const TextStyle(
                                          color: AppTheme.accent,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ],
                          ),
                          if (customer.referralCode.isNotEmpty) ...[
                            const Divider(color: Colors.white24, height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'كود الدعوة: ${customer.referralCode}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.accent),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(
                                        text: customer.referralCode));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('تم نسخ كود الدعوة')),
                                    );
                                  },
                                  icon: const Icon(Icons.copy, size: 16),
                                  label: const Text('نسخ'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'طلباتي السابقة (${state.customerOrders.length})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  if (state.customerOrders.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('لا توجد طلبات مسجلة حتى الآن',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textMuted)),
                      ),
                    )
                  else
                    ...state.customerOrders.map((order) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text('طلب رقم #${order.id}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              '${order.createdAt}\nالحالة: ${order.status}',
                            ),
                            isThreeLine: true,
                            trailing: Text(
                              state.formatPrice(order.totalAmount),
                              style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w800),
                            ),
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}
