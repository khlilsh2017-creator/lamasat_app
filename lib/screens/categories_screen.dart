import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';

class CategoriesScreen extends StatelessWidget {
  final VoidCallback onCategorySelected;

  const CategoriesScreen({super.key, required this.onCategorySelected});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();

    return Scaffold(
      appBar: AppBar(title: const Text('أقسام المتجر')),
      body: state.categories.isEmpty
          ? const Center(
              child: Text(
                'جاري تحميل الأقسام...',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(14),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
              ),
              itemCount: state.categories.length,
              itemBuilder: (_, index) {
                final cat = state.categories[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    state.refreshProducts(category: cat.name);
                    onCategorySelected();
                  },
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.category_rounded,
                              color: AppTheme.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            cat.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
