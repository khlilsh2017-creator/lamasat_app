import 'package:flutter/material.dart';

/// نص عربي آمن ضد انعكاس الأرقام والأسعار والمقاسات في متصفح الويب (Flutter Web HTML RTL)
/// يعزل كل رقم أو سعر أو مقاس (مثل 1500، 12,900، 30×40، 2.5L) داخل Directionality(LTR) صريح.
class BidiSafeText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  const BidiSafeText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  static final RegExp _numericTokenRegex = RegExp(
    r'#?\d[\d,\.\-\/:×xX\*+]*\d*(?:%|cm|mm|ml|kg|mAh|GB|MB|Hz|W|V|L|g|m)?|[٠-٩][٠-٩,\.\-\/:×xX\*+]*[٠-٩]*',
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty || !_numericTokenRegex.hasMatch(text)) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
      );
    }

    final defaultStyle = DefaultTextStyle.of(context).style.merge(style);
    final spans = <InlineSpan>[];
    int lastEnd = 0;

    for (final match in _numericTokenRegex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      final token = match.group(0)!;
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              token,
              textDirection: TextDirection.ltr,
              style: defaultStyle,
            ),
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return Text.rich(
      TextSpan(style: defaultStyle, children: spans),
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip),
      textAlign: textAlign,
    );
  }
}
