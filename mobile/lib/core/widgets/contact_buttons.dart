import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';

/// أزرار التواصل: اتصال + واتساب.
class ContactButtons extends StatelessWidget {
  const ContactButtons({super.key, required this.phone, this.compact = false});

  final String? phone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (phone == null || phone!.isEmpty) return const SizedBox.shrink();

    final String cleaned = phone!.replaceAll(RegExp(r'\D'), '');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ElevatedButton.icon(
          onPressed: () => _call(cleaned),
          icon: const Icon(Icons.call_rounded, size: 18),
          label: const Text('اتصال'),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18, vertical: 10),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () => _whatsapp(cleaned),
          icon: const Icon(Icons.chat_rounded, size: 18),
          label: const Text('واتساب'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF128C7E),
            side: const BorderSide(color: Color(0xFF128C7E), width: 1.2),
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18, vertical: 10),
          ),
        ),
      ],
    );
  }

  Future<void> _call(String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _whatsapp(String number) async {
    final Uri uri = Uri.parse(
      'https://wa.me/${AppConstants.whatsappPhonePrefix}$number',
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// صف معلومة في شاشات التفاصيل: أيقونة + عنوان + قيمة.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.label, required this.value, this.valueColor});

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Text('$label: ', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 14)),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}
