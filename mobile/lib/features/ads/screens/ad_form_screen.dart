import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/attachment_info.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/net_image.dart';
import '../data/ad_model.dart';
import '../data/ad_repository.dart';

/// نموذج إضافة/تعديل إعلان مع صور متعددة.
class AdFormScreen extends StatefulWidget {
  const AdFormScreen({super.key, this.editId});

  final int? editId;

  @override
  State<AdFormScreen> createState() => _AdFormScreenState();
}

class _AdFormScreenState extends State<AdFormScreen> {
  final AdRepository _repo = AdRepository();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _body = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _place = TextEditingController();

  List<AdCategory> _categories = <AdCategory>[];
  int? _categoryId;

  // الصور الجديدة المختارة
  final List<String> _newImages = <String>[];
  // الصور القديمة (في حالة التعديل) مع إمكانية الحذف
  final List<AttachmentInfo> _existingImages = <AttachmentInfo>[];
  final List<int> _removedIds = <int>[];

  bool _loading = false;
  bool _loadingItem = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.editId != null) _loadExisting();
  }

  Future<void> _loadCategories() async {
    try {
      final List<AdCategory> cats = await _repo.getCategories();
      if (!mounted) return;
      setState(() => _categories = cats);
    } catch (_) {}
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingItem = true);
    try {
      final Ad ad = await _repo.getById(widget.editId!);
      if (!mounted) return;
      setState(() {
        _title.text = ad.title;
        _body.text = ad.body;
        _price.text = ad.price?.toString() ?? '';
        _phone.text = ad.phone ?? '';
        _place.text = ad.place ?? '';
        _categoryId = ad.categoryId;
        _existingImages
          ..clear()
          ..addAll(ad.images);
        _loadingItem = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingItem = false);
      showAppSnack(context, e.message, error: true);
    }
  }

  Future<void> _pickImage() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (file != null && _newImages.length + _existingImages.length < 6) {
      setState(() => _newImages.add(file.path));
    }
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      if (widget.editId == null) {
        await _repo.create(
          title: _title.text.trim(),
          body: _body.text.trim(),
          price: _price.text.trim().isEmpty ? null : double.tryParse(_price.text.trim()),
          phone: _phone.text.trim(),
          place: _place.text.trim(),
          categoryId: _categoryId,
          imagePaths: _newImages,
        );
      } else {
        await _repo.update(
          widget.editId!,
          title: _title.text.trim(),
          body: _body.text.trim(),
          price: _price.text.trim().isEmpty ? null : double.tryParse(_price.text.trim()),
          phone: _phone.text.trim(),
          place: _place.text.trim(),
          categoryId: _categoryId,
          imagePaths: _newImages,
          removeAttachmentIds: _removedIds,
        );
      }
      if (!mounted) return;
      showAppSnack(context, widget.editId == null ? 'تم نشر الإعلان' : 'تم حفظ التعديلات');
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
      appBar: AppBar(title: Text(widget.editId == null ? 'إعلان جديد' : 'تعديل الإعلان')),
      body: _loadingItem
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppTextField(
                      controller: _title,
                      label: 'عنوان الإعلان',
                      hint: 'مثال: تلاجة 14 قدم للبيع',
                      prefixIcon: Icons.title_rounded,
                      validator: (String? v) => validateRequired(v, field: 'عنوان الإعلان'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _body,
                      label: 'التفاصيل',
                      hint: 'اكتب تفاصيل الإعلان...',
                      maxLines: 5,
                      validator: (String? v) => validateRequired(v, field: 'التفاصيل'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            controller: _price,
                            label: 'السعر (اختياري)',
                            hint: 'مثال: 3500',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textDirection: TextDirection.ltr,
                            validator: validateNumeric,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _place,
                            label: 'المكان (اختياري)',
                            hint: 'مثال: جوار المسجد',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            controller: _phone,
                            label: 'رقم للتواصل (اختياري)',
                            hint: '01xxxxxxxxx',
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            prefixIcon: Icons.phone_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _categories.isEmpty
                              ? const SizedBox.shrink()
                              : DropdownButtonFormField<int>(
                                  initialValue: _categoryId,
                                  decoration: const InputDecoration(
                                    labelText: 'التصنيف',
                                  ),
                                  items: <DropdownMenuItem<int>>[
                                    const DropdownMenuItem<int>(
                                      value: null,
                                      child: Text('بدون تصنيف'),
                                    ),
                                    for (final AdCategory c in _categories)
                                      DropdownMenuItem<int>(
                                        value: c.id,
                                        child: Text(c.name),
                                      ),
                                  ],
                                  onChanged: (int? v) => setState(() => _categoryId = v),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('الصور (حتى 6 صور)', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final AttachmentInfo img in _existingImages)
                          Stack(
                            children: <Widget>[
                              NetImage(url: img.url, width: 84, height: 84, radius: 12),
                              Positioned(
                                top: 4,
                                left: 4,
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _existingImages.remove(img);
                                    _removedIds.add(img.id);
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded,
                                        size: 13, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        for (final String path in _newImages)
                          Stack(
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(path),
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                left: 4,
                                child: GestureDetector(
                                  onTap: () => setState(() => _newImages.remove(path)),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded,
                                        size: 13, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (_newImages.length + _existingImages.length < 6)
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Icon(Icons.add_a_photo_rounded,
                                  color: AppColors.accent, size: 26),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    AppButton(
                      label: widget.editId == null ? 'نشر الإعلان' : 'حفظ التعديلات',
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
