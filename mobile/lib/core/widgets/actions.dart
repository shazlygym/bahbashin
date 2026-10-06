import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../theme/app_colors.dart';

/// أسباب الإبلاغ الجاهزة.
const List<String> reportReasons = <String>[
  'محتوى غير لائق',
  'إعلان مضلل أو نصب',
  'بيانات تواصل خاطئة',
  'محتوى مكرر',
  'سبب آخر',
];

/// شيت الإبلاغ عن محتوى.
Future<void> showReportSheet(BuildContext context, {required String type, required int id}) async {
  String reason = reportReasons.first;
  final TextEditingController note = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return StatefulBuilder(
        builder: (BuildContext context, void Function(void Function()) setState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.flag_rounded, color: AppColors.danger, size: 20),
                    const SizedBox(width: 8),
                    Text('الإبلاغ عن المحتوى', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 16),
                RadioGroup<String>(
                  groupValue: reason,
                  onChanged: (String? v) => setState(() => reason = v!),
                  child: Column(
                    children: <Widget>[
                      for (final String r in reportReasons)
                        RadioListTile<String>(
                          value: r,
                          contentPadding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          title: Text(r, style: Theme.of(context).textTheme.bodyMedium),
                        ),
                    ],
                  ),
                ),
                TextField(
                  controller: note,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'ملاحظة إضافية (اختياري)'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('إلغاء'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        onPressed: () async {
                          try {
                            await ApiClient.I.post(
                              '/reports',
                              data: <String, dynamic>{
                                'reportable_type': type,
                                'reportable_id': id,
                                'reason': reason,
                                'note': note.text.trim(),
                              },
                            );
                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(
                                  content: Text('تم إرسال الإبلاغ للإدارة، شكرًا لمساهمتك.'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            }
                          } on ApiException catch (e) {
                            if (sheetContext.mounted) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(content: Text(e.message), backgroundColor: AppColors.danger),
                              );
                            }
                          }
                        },
                        child: const Text('إرسال الإبلاغ'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// تأكيد إجراء.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String confirmLabel = 'تأكيد',
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// رسالة نجاح/خطأ سريعة.
void showAppSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.danger : AppColors.success,
    ),
  );
}
