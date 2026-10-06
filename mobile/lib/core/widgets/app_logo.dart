import 'package:flutter/material.dart';

/// شعار التطبيق: أيقونة بدائرة خضراء + التسمية.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.withName = false});

  final double size;
  final bool withName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[Color(0xFF2D5F3F), Color(0xFF3D7A54)],
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF2D5F3F).withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            Icons.cottage_rounded,
            color: const Color(0xFFD4A93D),
            size: size * 0.55,
          ),
        ),
      ],
    );
  }
}
