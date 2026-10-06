import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/router.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_logo.dart';

/// خطوة 1: إدخال رقم الهاتف لإرسال كود التحقق.
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final TextEditingController _phone = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  bool _loading = false;

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      await ApiClient.I.post(
        '/auth/otp/request',
        data: <String, dynamic>{'phone': _phone.text.trim()},
      );

      if (!mounted) return;
      Navigator.pushNamed(
        context,
        Routes.otp,
        arguments: _phone.text.trim(),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const AppLogo(size: 84),
                  const SizedBox(height: 16),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'خدمات القرية كلها في تطبيق واحد',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 40),
                  AppTextField(
                    controller: _phone,
                    label: 'رقم الهاتف',
                    hint: '01xxxxxxxxx',
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    prefixIcon: Icons.phone_android_rounded,
                    validator: validatePhone,
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'إرسال كود التحقق',
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 14),
                  if (!AppState.I.isLoggedIn)
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('تخطي - تصفح بدون تسجيل'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
