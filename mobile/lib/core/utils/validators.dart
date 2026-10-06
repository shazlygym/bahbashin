/// التحقق من صحة رقم الهاتف المصري.
String? validatePhone(String? value) {
  final String v = (value ?? '').trim();
  if (v.isEmpty) return 'اكتب رقم الهاتف';
  if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(v)) {
    return 'رقم الهاتف لازم يكون 11 رقم ويبدأ بـ 01';
  }
  return null;
}

String? validateRequired(String? value, {String field = 'الحقل'}) {
  if ((value ?? '').trim().isEmpty) return 'اكتب $field';
  return null;
}

String? validateName(String? value) {
  final String v = (value ?? '').trim();
  if (v.isEmpty) return 'اكتب الاسم';
  if (v.length < 3) return 'الاسم قصير جدًا';
  return null;
}

String? validateNumeric(String? value, {String field = 'الرقم'}) {
  final String v = (value ?? '').trim();
  if (v.isEmpty) return null; // اختياري
  final double? n = double.tryParse(v);
  if (n == null || n < 0) return 'اكتب $field صحيح';
  return null;
}
