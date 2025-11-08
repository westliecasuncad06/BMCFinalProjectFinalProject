import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// PesoText renders a Philippine Peso amount with a very defensive glyph strategy so
/// the "₱" symbol shows in release builds even when a custom font (e.g. GoogleFonts Poppins)
/// fails to bundle the glyph or runtime fetching is disabled / offline.
///
/// Strategies used:
/// 1. Use the Unicode code point (\u20B1) explicitly.
/// 2. Render the symbol in its own TextSpan with a wide fallback chain (Poppins -> Roboto -> Noto Sans -> system sans).
/// 3. Allow providing a custom [style]; amount part inherits exactly that style.
/// 4. Uses intl NumberFormat for locale-aware grouping if desired in the future.
class PesoText extends StatelessWidget {
  final double amount;
  final TextStyle? style;
  final int fractionDigits;
  final bool useGrouping;

  const PesoText({
    super.key,
    required this.amount,
    this.style,
    this.fractionDigits = 2,
    this.useGrouping = false,
  });


  String _formatAmount() {
    if (useGrouping) {
      final format = NumberFormat.currency(
        locale: 'en_PH',
        symbol: '', // symbol handled manually
        decimalDigits: fractionDigits,
      );
      return format.format(amount).trim();
    }
    return amount.toStringAsFixed(fractionDigits);
  }

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final symbolStyle = base.copyWith(
      // Remove explicit fontFamily so system can pick a glyph if primary font lacks it.
      fontFamily: base.fontFamily, // keep if set, but supply fallbacks.
      fontFamilyFallback: const [
        'Poppins', // primary custom font (if present)
        'Roboto', // Android default
        'Noto Sans', // broad Unicode coverage
        'sans-serif',
      ],
    );

    final amountText = _formatAmount();

    return RichText(
      text: TextSpan(
        style: base,
        children: [
          TextSpan(text: '\u20B1', style: symbolStyle),
          TextSpan(text: amountText),
        ],
      ),
    );
  }

  /// Inline span helper when composing your own RichText.
  static TextSpan inline({
    required double amount,
    required TextStyle style,
    int fractionDigits = 2,
    bool useGrouping = false,
  }) {
    final formatted = useGrouping
        ? NumberFormat.currency(locale: 'en_PH', symbol: '', decimalDigits: fractionDigits)
            .format(amount)
            .trim()
        : amount.toStringAsFixed(fractionDigits);
    return TextSpan(children: [
      TextSpan(
        text: '\u20B1',
        style: style.copyWith(fontFamilyFallback: const ['Poppins', 'Roboto', 'Noto Sans', 'sans-serif']),
      ),
      TextSpan(text: formatted, style: style),
    ]);
  }
}
