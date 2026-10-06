import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

/// خطوة 3 (للمستخدم الجديد فقط): إدخال الاسم لإتمام التسجيل.
class NameScreen extends StatefulWidget {
  const NameScreen({super.key});

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  final TextEditingController _name = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  bool _loading = false;

  String get _phone => (ModalRoute.of(context)?.settings.arguments as String?) ?? '';

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      final Map<String, dynamic> res = await ApiClient.I.post(
        '/auth/otp/verify',
        data: <String, dynamic>{
          'phone': _phone,
          'name': _name.text.trim(),
        },
      );

      // التحقق اتمرر الأول، فالكود هنا نفسه مستهلك → السيرفر هيطلب كود جديد
      // إلا لو الرقم اتعمل له تسجيل بالفعل. لو رجع خطأ كود، نرجع لشاشة الكود.
      if (res['token'] != null) {
        await AppState.I.setSession(
          res['token'] as String,
          AppUser.fromJson(res['user'] as Map<String, dynamic>),
        );
        if (!mounted) return;
        Navigator.popUntil(context, (Route<dynamic> r) => r.isFirst);
      }
    } on ApiException catch (e) {
      if (!mounted) return;

      if (e.fieldErrors?.containsKey('code') ?? false) {
        // الكود اتبع مرة التحقق الأولى → نرجع للمستخدم يدخل الكود تاني
        Navigator.popUntil(context, (Route<dynamic> r) => !r.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اكتب الكود مرة تانية لإتمام التسجيل')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إتمام التسجيل')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 12),
                Text(
                  'أهلاً بيك في بهبشين',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'اكتب اسمك زي ما تحب الناس تشوفه في التعليقات والمنشورات',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                AppTextField(
                  controller: _name,
                  label: 'الاسم',
                  hint: 'مثال: محمد عبد الله',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: validateName,
                ),
                const SizedBox(height: 20),
                AppButton(label: 'إنشاء الحساب', loading: _loading, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
