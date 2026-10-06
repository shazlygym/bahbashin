import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// عرض النجوم - قراءة أو تفاعلي. أيقونات Material بدل الرموز النصية.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.value,
    this.size = 18,
    this.onChanged,
    this.showValue = false,
  });

  /// القيمة الحالية من 0 إلى 5.
  final double value;

  final double size;

  /// لو مش null يبقى تفاعلي (نموذج التقييم).
  final ValueChanged<int>? onChanged;

  final bool showValue;

  @override
  Widget build(BuildContext context) {
    const Color active = AppColors.secondary;
    final Color inactive = Theme.of(context).colorScheme.outline.withValues(alpha: 0.4);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Icon(
                value >= i
                    ? Icons.star_rounded
                    : (value >= i - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
                size: size,
                color: value >= i - 0.5 ? active : inactive,
              ),
            ),
          ),
        if (showValue) ...<Widget>[
          const SizedBox(width: 6),
          Text(
            value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1),
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: size * 0.72,
              fontWeight: FontWeight.w700,
              color: active,
            ),
          ),
        ],
      ],
    );
  }
}
