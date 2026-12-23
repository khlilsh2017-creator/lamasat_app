import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import 'bidi_safe_text.dart';
import 'price_text.dart';

/// نافذة منبثقة احترافية لاختيار مقاس أو شكل واحد أو أكثر للمنتج دفعة واحدة
/// مع معاينة فورية لصورة كل شكل وحفظ صورة كل شكل بشكل مستقل في السلة
Future<ProductSize?> showVariantPickerSheet(
  BuildContext context,
  Product product, {
  ProductSize? initialSize,
  int initialQty = 1,
}) {
  return showModalBottomSheet<ProductSize>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _VariantPickerSheet(
      product: product,
      initialSize: initialSize,
      initialQty: initialQty,
    ),
  );
}

class _VariantPickerSheet extends StatefulWidget {
  final Product product;
  final ProductSize? initialSize;
  final int initialQty;

  const _VariantPickerSheet({
    required this.product,
    this.initialSize,
    required this.initialQty,
  });

  @override
  State<_VariantPickerSheet> createState() => _VariantPickerSheetState();
}

class _VariantPickerSheetState extends State<_VariantPickerSheet> {
  final Map<int, int> _quantities = {};
  int _focusedIndex = 0;

  @override
  void initState() {
    super.initState();
    final sizes = widget.product.sizes;
    if (sizes.isEmpty) return;

    int startIdx = 0;
    if (widget.initialSize != null) {
      final found = sizes.indexWhere(
        (s) =>
            s.displayName == widget.initialSize!.displayName &&
            s.image == widget.initialSize!.image,
      );
      if (found >= 0 && !sizes[found].outOfStock) {
        startIdx = found;
      }
    }
    if (sizes[startIdx].outOfStock) {
      final firstAvailable = sizes.indexWhere((s) => !s.outOfStock);
      if (firstAvailable >= 0) startIdx = firstAvailable;
    }

    _focusedIndex = startIdx;
    if (!sizes[startIdx].outOfStock) {
      _quantities[startIdx] = widget.initialQty < 1 ? 1 : widget.initialQty;
    }
  }

  ProductSize get _focusedVariant => widget.product.sizes[_focusedIndex];

  double _priceOf(ProductSize s) =>
      s.price > 0 ? s.price : widget.product.price;

  String get _previewImage => _focusedVariant.image.isNotEmpty
      ? _focusedVariant.image
      : widget.product.image;

  int get _selectedVariantsCount =>
      _quantities.values.where((q) => q > 0).length;

  int get _totalPieces =>
      _quantities.values.fold(0, (sum, q) => sum + (q > 0 ? q : 0));

  double get _totalPrice {
    double sum = 0;
    _quantities.forEach((idx, qty) {
      if (qty > 0 && idx >= 0 && idx < widget.product.sizes.length) {
        sum += _priceOf(widget.product.sizes[idx]) * qty;
      }
    });
    return sum;
  }

  void _updateVariantQty(int index, int delta) {
    final s = widget.product.sizes[index];
    if (s.outOfStock) return;
    setState(() {
      _focusedIndex = index;
      final next = (_quantities[index] ?? 0) + delta;
      if (next <= 0) {
        _quantities.remove(index);
      } else {
        _quantities[index] = next;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sizes = widget.product.sizes;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? LamasatColors.cardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).viewPadding.bottom + 16,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: LamasatColors.mutedLight.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // معاينة الصورة الحية للشكل المحدد
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 86,
                    height: 86,
                    color: isDark
                        ? const Color(0xFF0E1A30)
                        : const Color(0xFFF6F8FC),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _previewImage.isNotEmpty
                          ? Image.network(
                              _previewImage,
                              key: ValueKey(_previewImage),
                              width: 86,
                              height: 86,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported_outlined,
                                size: 32,
                                color: LamasatColors.mutedLight,
                              ),
                            )
                          : const Icon(
                              Icons.shopping_bag_outlined,
                              size: 32,
                              color: LamasatColors.mutedLight,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BidiSafeText(
                        widget.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 5),
                      PriceText(
                        baseYer: _priceOf(_focusedVariant),
                        currency: state.currency,
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: isDark
                              ? LamasatColors.orangeLight
                              : LamasatColors.blue,
                        ),
                      ),
                      const SizedBox(height: 3),
                      BidiSafeText(
                        'المعاينة: ${_focusedVariant.displayName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LamasatColors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: LamasatColors.blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.layers_rounded,
                      size: 16, color: LamasatColors.blue),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'يمكنك اختيار أكثر من مقاس أو شكل معاً وتحديد الكمية لكل شكل',
                      style: TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w700,
                        color: LamasatColors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sizes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, idx) {
                  final s = sizes[idx];
                  final qty = _quantities[idx] ?? 0;
                  final isSelected = qty > 0;
                  final isFocused = _focusedIndex == idx;
                  final thumb =
                      s.image.isNotEmpty ? s.image : widget.product.image;

                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: s.outOfStock
                        ? null
                        : () {
                            setState(() {
                              _focusedIndex = idx;
                              if (qty == 0) {
                                _quantities[idx] = 1;
                              }
                            });
                          },
                    child: Opacity(
                      opacity: s.outOfStock ? 0.45 : 1,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? LamasatColors.blue.withOpacity(0.08)
                              : (isDark
                                  ? LamasatColors.bgDark
                                  : const Color(0xFFF8FAFC)),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? LamasatColors.blue
                                : (isFocused
                                    ? LamasatColors.orange
                                    : (isDark
                                        ? LamasatColors.borderDark
                                        : LamasatColors.borderLight)),
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: thumb.isNotEmpty
                                      ? Image.network(
                                          thumb,
                                          width: 56,
                                          height: 56,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            width: 56,
                                            height: 56,
                                            color: Colors.black12,
                                            child: const Icon(
                                                Icons.image_outlined),
                                          ),
                                        )
                                      : Container(
                                          width: 56,
                                          height: 56,
                                          color: Colors.black12,
                                          child:
                                              const Icon(Icons.image_outlined),
                                        ),
                                ),
                                if (isSelected)
                                  Positioned(
                                    top: 3,
                                    left: 3,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: LamasatColors.orange,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BidiSafeText(
                                    s.displayName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                      color: isSelected
                                          ? (isDark
                                              ? LamasatColors.orangeLight
                                              : LamasatColors.blue)
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (s.outOfStock)
                                    const Text(
                                      'نفد من المخزون',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: LamasatColors.danger,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    )
                                  else
                                    PriceText(
                                      baseYer: _priceOf(s),
                                      currency: state.currency,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: LamasatColors.orange,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (!s.outOfStock)
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? LamasatColors.cardDark
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? LamasatColors.blue.withOpacity(0.4)
                                        : (isDark
                                            ? LamasatColors.borderDark
                                            : LamasatColors.borderLight),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 32, minHeight: 32),
                                      onPressed: qty > 0
                                          ? () => _updateVariantQty(idx, -1)
                                          : null,
                                      icon: const Icon(Icons.remove_rounded,
                                          size: 18),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: Text(
                                        '$qty',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                          color: isSelected
                                              ? LamasatColors.blue
                                              : LamasatColors.mutedLight,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 32, minHeight: 32),
                                      onPressed: () =>
                                          _updateVariantQty(idx, 1),
                                      icon: const Icon(Icons.add_rounded,
                                          size: 18,
                                          color: LamasatColors.orange),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LamasatColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _totalPieces == 0
                  ? null
                  : () {
                      ProductSize? lastAdded;
                      _quantities.forEach((idx, qty) {
                        if (qty > 0 && idx < sizes.length) {
                          final v = sizes[idx];
                          state.addToCart(widget.product, size: v, qty: qty);
                          lastAdded = v;
                        }
                      });
                      final variantsCount = _selectedVariantsCount;
                      final piecesCount = _totalPieces;
                      Navigator.pop(context, lastAdded ?? _focusedVariant);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: LamasatColors.blue,
                          content: Text(
                            variantsCount > 1
                                ? 'تمت إضافة $variantsCount أشكال ($piecesCount قطع) إلى السلة بنجاح'
                                : 'تمت إضافة "${widget.product.name}" إلى السلة بنجاح',
                            style: const TextStyle(color: Colors.white),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: _totalPieces == 0
                  ? const Text('اختر مقاساً أو شكلاً واحداً على الأقل')
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _selectedVariantsCount > 1
                              ? 'إضافة $_selectedVariantsCount أشكال ($_totalPieces) • '
                              : 'إضافة للسلة ($_totalPieces) • ',
                        ),
                        PriceText(
                          baseYer: _totalPrice,
                          currency: state.currency,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
