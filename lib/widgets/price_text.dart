import 'package:flutter/material.dart';
import '../models/store_models.dart';

/// ويدجت عرض السعر بطريقة تمنع انقلاب الأرقام نهائياً في واجهة RTL
/// يفرض اتجاه LTR صريح على الرقم مع الفاصلة ثم يضع العملة بجانبه.
class PriceText extends StatelessWidget {
  final double baseYer;
  final StoreCurrency currency;
  final TextStyle? style;
  final String prefix;

  const PriceText({
    super.key,
    required this.baseYer,
    required this.currency,
    this.style,
    this.prefix = '',
  });

  @override
  Widget build(BuildContext context) {
    final numStr = currency.formatNumberOnly(baseYer);
    final label = currency.shortLabel;

    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (prefix.isNotEmpty) Text(prefix, style: style),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            numStr,
            textDirection: TextDirection.ltr,
            style: style,
            maxLines: 1,
            softWrap: false,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: style,
          maxLines: 1,
          softWrap: false,
        ),
      ],
    );
  }
}

/// ويدجت لعرض أي رقم (مثل النقاط أو المبالغ) باتجاه LTR مضمون بدون انقلاب
class LtrNumberText extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String suffix;

  const LtrNumberText({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final formatted = StoreCurrencyX.formatIntWithCommas(value);
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            formatted,
            textDirection: TextDirection.ltr,
            style: style,
            maxLines: 1,
          ),
        ),
        if (suffix.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(suffix, style: style),
        ],
      ],
    );
  }
}
