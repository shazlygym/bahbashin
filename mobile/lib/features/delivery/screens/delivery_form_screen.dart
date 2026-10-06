import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/paged_result.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../shops/data/shop_model.dart';
import '../../shops/data/shops_repository.dart';
import '../data/delivery_repository.dart';

/// نموذج طلب دليفري جديد (إنشاء فقط - الطلب بيتجهز مرة واحدة).
class DeliveryFormScreen extends StatefulWidget {
  const DeliveryFormScreen({super.key, this.editId});

  // موجود لتوافق الراوتر - الشاشة دي إنشاء فقط وبتتجاهله.
  final int? editId;

  @override
  State<DeliveryFormScreen> createState() => _DeliveryFormScreenState();
}

class _DeliveryFormScreenState extends State<DeliveryFormScreen> {
  final DeliveryRepository _repo = DeliveryRepository();
  final ShopsRepository _shopsRepo = ShopsRepository();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _items = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _shopName = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  late final Future<List<Shop>> _shopsFuture;
  int? _shopId; // null = محل تاني

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _shopsFuture = _shopsRepo.getPaged(page: 1).then((PagedResult<Shop> p) => p.items);
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      await _repo.create(
        items: _items.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        shopId: _shopId,
        shopName: _shopId == null ? _shopName.text.trim() : null,
        notes: _notes.text.trim(),
      );
      if (!mounted) return;
      showAppSnack(context, 'تم إرسال طلبك، هنتواصل معاك');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلب جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(
                controller: _items,
                label: 'الطلب',
                hint: 'اكتب طلبك: مثال كيلو سكر + عشرة أرغفة',
                maxLines: 4,
                prefixIcon: Icons.shopping_basket_rounded,
                validator: (String? v) => validateRequired(v, field: 'الطلب'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _address,
                label: 'العنوان',
                hint: 'العنوان بالتفصيل',
                maxLines: 2,
                prefixIcon: Icons.location_on_rounded,
                validator: (String? v) => validateRequired(v, field: 'العنوان'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'رقم الموبايل',
                hint: '01xxxxxxxxx',
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                prefixIcon: Icons.phone_rounded,
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              // اختيار المحل من محلات القرية (أو محل تاني)
              FutureBuilder<List<Shop>>(
                future: _shopsFuture,
                builder: (BuildContext context, AsyncSnapshot<List<Shop>> snapshot) {
                  final List<Shop> shops =
                      snapshot.connectionState == ConnectionState.done && !snapshot.hasError
                          ? (snapshot.data ?? <Shop>[])
                          : const <Shop>[];
                  if (shops.isEmpty) return const SizedBox.shrink();
                  return DropdownButtonFormField<int>(
                    initialValue: _shopId,
                    decoration: const InputDecoration(labelText: 'المحل'),
                    items: <DropdownMenuItem<int>>[
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('محل تاني'),
                      ),
                      for (final Shop shop in shops)
                        DropdownMenuItem<int>(
                          value: shop.id,
                          child: Text(shop.name),
                        ),
                    ],
                    onChanged: (int? v) => setState(() => _shopId = v),
                  );
                },
              ),
              if (_shopId == null) ...<Widget>[
                const SizedBox(height: 16),
                AppTextField(
                  controller: _shopName,
                  label: 'اسم المحل (اختياري)',
                  hint: 'مثال: بقالة الحاج سيد',
                  prefixIcon: Icons.storefront_rounded,
                ),
              ],
              const SizedBox(height: 16),
              AppTextField(
                controller: _notes,
                label: 'ملاحظات (اختياري)',
                hint: 'مثال: التوصيل بعد المغرب',
                maxLines: 2,
              ),
              const SizedBox(height: 22),
              AppButton(
                label: 'إرسال الطلب',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
