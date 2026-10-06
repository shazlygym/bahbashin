import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شرائط حالة ملونة (حالة طلب دليفري، مفقود، مكتبة...).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color, this.compact = false});

  final String label;
  final Color color;
  final bool compact;

  static const Map<String, Color> deliveryColors = <String, Color>{
    'pending': AppColors.warning,
    'accepted': AppColors.info,
    'on_the_way': AppColors.accent,
    'delivered': AppColors.success,
    'cancelled': AppColors.danger,
  };

  static const Map<String, String> deliveryLabels = <String, String>{
    'pending': 'قيد المراجعة',
    'accepted': 'تم القبول',
    'on_the_way': 'في الطريق',
    'delivered': 'تم التوصيل',
    'cancelled': 'ملغي',
  };

  static const Map<String, Color> lostTypeColors = <String, Color>{
    'lost': AppColors.danger,
    'found': AppColors.success,
    'open': AppColors.info,
    'closed': AppColors.success,
    'available': AppColors.success,
    'unavailable': AppColors.danger,
  };

  static const Map<String, String> lostTypeLabels = <String, String>{
    'lost': 'مفقود',
    'found': 'معاين',
    'open': 'مفتوح',
    'closed': 'مغلق',
    'available': 'متاح',
    'unavailable': 'غير متاح',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
