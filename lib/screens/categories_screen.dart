import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/cached_product_image.dart';

class CategoriesScreen extends StatefulWidget {
  final VoidCallback onCategorySelected;

  const CategoriesScreen({super.key, required this.onCategorySelected});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<StoreState>().loadCategoryPreviews();
      }
    });
  }

  IconData _iconForCategory(String name) {
    if (name.contains('مطبخ') || name.contains('طبخ')) {
      return Icons.kitchen_rounded;
    }
    if (name.contains('كهرب') || name.contains('أجهز')) {
      return Icons.electrical_services_rounded;
    }
    if (name.contains('تنظيف') || name.contains('غسيل')) {
      return Icons.cleaning_services_rounded;
    }
    if (name.contains('ضياف') || name.contains('قهو') || name.contains('شاي')) {
      return Icons.coffee_rounded;
    }
    if (name.contains('ديكور') || name.contains('منزل')) {
      return Icons.chair_rounded;
    }
    if (name.contains('رمضان') || name.contains('عروض')) {
      return Icons.local_offer_rounded;
    }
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
              child: LamasatLogoLoader(size: 64),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemCount: state.categories.length,
              itemBuilder: (_, index) {
                final cat = state.categories[index];
                final previewUrls =
                    state.categoryPreviewImages[cat.name] ?? const <String>[];
                return _AnimatedCategoryCard(
                  index: index,
                  name: cat.name,
                  icon: _iconForCategory(cat.name),
                  previewImages: previewUrls,
                  isDark: isDark,
                  onTap: () {
                    // ننتقل فوراً للرئيسية أولاً لمنع أي تعليق بصري ثم نحدّث القسم
                    widget.onCategorySelected();
                    Future.microtask(
                      () => state.refreshProducts(category: cat.name),
                    );
                  },
                );
              },
            ),
    );
  }
}

/// بطاقة قسم متحركة تعرض رمز القسم ثم 2-3 صور من منتجات القسم ثم تعود للرمز بسلاسة
class _AnimatedCategoryCard extends StatefulWidget {
  final int index;
  final String name;
  final IconData icon;
  final List<String> previewImages;
  final bool isDark;
  final VoidCallback onTap;

  const _AnimatedCategoryCard({
    required this.index,
    required this.name,
    required this.icon,
    required this.previewImages,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_AnimatedCategoryCard> createState() => _AnimatedCategoryCardState();
}

class _AnimatedCategoryCardState extends State<_AnimatedCategoryCard> {
  Timer? _startDelay;
  Timer? _cycleTimer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _scheduleCycle();
  }

  @override
  void didUpdateWidget(covariant _AnimatedCategoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.previewImages.length != widget.previewImages.length) {
      _scheduleCycle();
    }
  }

  void _scheduleCycle() {
    _startDelay?.cancel();
    _cycleTimer?.cancel();
    if (widget.previewImages.isEmpty) {
      _step = 0;
      return;
    }
    final staggerMs = (widget.index % 6) * 450;
    _startDelay = Timer(Duration(milliseconds: staggerMs), () {
      if (!mounted) return;
      _cycleTimer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
        if (!mounted || widget.previewImages.isEmpty) return;
        final totalFrames = 1 + widget.previewImages.take(3).length;
        setState(() {
          _step = (_step + 1) % totalFrames;
        });
      });
    });
  }

  @override
  void dispose() {
    _startDelay?.cancel();
    _cycleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.previewImages.take(3).toList();
    final totalFrames = 1 + photos.length;
    final currentStep = _step % totalFrames;
    final showingPhoto = currentStep > 0 && (currentStep - 1) < photos.length;
    final photoUrl = showingPhoto ? photos[currentStep - 1] : '';

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: widget.isDark ? LamasatColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isDark
                ? LamasatColors.borderDark
                : LamasatColors.borderLight,
          ),
          boxShadow: LamasatFX.softShadow(widget.isDark),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 76,
              width: 76,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.88, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                child: showingPhoto
                    ? ClipRRect(
                        key: ValueKey('img_$photoUrl'),
                        borderRadius: BorderRadius.circular(18),
                        child: CachedProductImage(
                          imageUrl: photoUrl,
                          width: 76,
                          height: 76,
                          fit: BoxFit.cover,
                          placeholder: _buildIconBadge(),
                          errorWidget: _buildIconBadge(),
                        ),
                      )
                    : _buildIconBadge(),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.2,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconBadge() {
    return Container(
      key: const ValueKey('cat_icon'),
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: LamasatColors.blue.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        widget.icon,
        color: LamasatColors.orange,
        size: 30,
      ),
    );
  }
}
