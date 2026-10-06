import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/router.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';

/// خطوة 2: إدخال كود التحقق (6 خانات).
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _digits =
      List<TextEditingController>.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List<FocusNode>.generate(6, (_) => FocusNode());
  bool _loading = false;

  String get _phone => (ModalRoute.of(context)?.settings.arguments as String?) ?? '';

  String get _code => _digits.map((TextEditingController c) => c.text).join();

  Future<void> _verify() async {
    if (_code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب كود التحقق كامل (6 أرقام)')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final Map<String, dynamic> res = await ApiClient.I.post(
        '/auth/otp/verify',
        data: <String, dynamic>{'phone': _phone, 'code': _code},
      );

      // مستخدم جديد → خطوة الاسم
      if (res['is_new_user'] == false && res['token'] != null) {
        await _completeLogin(res);
      } else if (mounted) {
        Navigator.pushReplacementNamed(context, Routes.name, arguments: _phone);
      }
    } on ApiException catch (e) {
      if (mounted) {
        // رقم جديد يحتاج اسمًا → نروح لخطوة الاسم
        if (e.fieldErrors?.containsKey('name') ?? false) {
          Navigator.pushReplacementNamed(context, Routes.name, arguments: _phone);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
          _clearDigits();
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _completeLogin(Map<String, dynamic> res) async {
    await AppState.I.setSession(
      res['token'] as String,
      AppUser.fromJson(res['user'] as Map<String, dynamic>),
    );
    if (!mounted) return;
    // الرجوع للشل الرئيسي بعد نجاح الدخول
    Navigator.popUntil(context, (Route<dynamic> r) => r.isFirst);
  }

  void _clearDigits() {
    for (final TextEditingController c in _digits) {
      c.clear();
    }
    _nodes.first.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 20),
              const Center(child: AppLogo(size: 64)),
              const SizedBox(height: 20),
              Text(
                'كود التحقق',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'اكتب الكود المرسل على رقم\n$_phone',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < 6; i++) _digitBox(i),
                ],
              ),
              const SizedBox(height: 28),
              AppButton(label: 'تأكيد', loading: _loading, onPressed: _verify),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('تغيير رقم الهاتف'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _digitBox(int i) {
    return Container(
      width: 46,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: _digits[i],
        focusNode: _nodes[i],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: Theme.of(context).textTheme.titleLarge,
        decoration: const InputDecoration(counterText: ''),
        onChanged: (String v) {
          if (v.length == 1 && i < 5) {
            _nodes[i + 1].requestFocus();
          } else if (v.isEmpty && i > 0) {
            _nodes[i - 1].requestFocus();
          }
          if (_code.length == 6) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    for (final TextEditingController c in _digits) {
      c.dispose();
    }
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }
}
