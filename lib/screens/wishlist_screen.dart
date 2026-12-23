import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  final VoidCallback? onShopNow;

  const WishlistScreen({super.key, this.onShopNow});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final items = state.wishlistedProducts;

    return Scaffold(
      appBar: AppBar(title: const Text('قائمة المفضلة')),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite_border_rounded,
                        size: 72, color: LamasatColors.orange),
                    const SizedBox(height: 12),
                    const Text('قائمة المفضلة فارغة حالياً',
                        style: TextStyle(
                            fontSize: 16.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('اضغط على القلب في أي منتج لحفظه هنا',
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
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.67,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => ProductCard(product: items[i]),
            ),
    );
  }
}
