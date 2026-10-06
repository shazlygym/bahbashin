import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// زر التطبيق الأساسي مع حالة تحميل.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.outlined = false,
    this.icon,
    this.expand = true,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool outlined;
  final IconData? icon;
  final bool expand;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Widget child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (loading) ...<Widget>[
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...<Widget>[
          Icon(icon, size: 19),
          const SizedBox(width: 8),
        ],
        Text(label),
      ],
    );

    final ButtonStyle base = ElevatedButton.styleFrom(
      backgroundColor: outlined ? Theme.of(context).scaffoldBackgroundColor : (color ?? AppColors.primary),
      foregroundColor: outlined ? (color ?? AppColors.primary) : Colors.white,
      side: outlined ? BorderSide(color: color ?? AppColors.primary, width: 1.4) : null,
    );

    return SizedBox(
      width: expand ? double.infinity : null,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: base,
        child: child,
      ),
    );
  }
}
