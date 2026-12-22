import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';

class CategoriesScreen extends StatelessWidget {
  final VoidCallback onCategorySelected;

  const CategoriesScreen({super.key, required this.onCategorySelected});

  IconData _iconForCategory(String name) {
    if (name.contains('مطبخ') || name.contains('طبخ')) return Icons.kitchen_rounded;
    if (name.contains('كهرب') || name.contains('أجهز')) return Icons.electrical_services_rounded;
    if (name.contains('تنظيف') || name.contains('غسيل')) return Icons.cleaning_services_rounded;
    if (name.contains('ضياف') || name.contains('قهو') || name.contains('شاي')) return Icons.coffee_rounded;
    if (name.contains('ديكور') || name.contains('منزل')) return Icons.chair_rounded;
    if (name.contains('رمضان') || name.contains('عروض')) return Icons.local_offer_rounded;
    return Icons.category_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('أقسام لمسات منزلية')),
      body: state.categories.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: LamasatColors.gold),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.32,
              ),
              itemCount: state.categories.length,
              itemBuilder: (_, index) {
                final cat = state.categories[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    state.refreshProducts(category: cat.name);
                    onCategorySelected();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? LamasatColors.cardDark : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: LamasatColors.gold.withOpacity(0.28),
                      ),
                      boxShadow: LamasatFX.softShadow(isDark),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LamasatFX.navyHeader,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: LamasatColors.gold,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            _iconForCategory(cat.name),
                            color: LamasatColors.goldLight,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          cat.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
