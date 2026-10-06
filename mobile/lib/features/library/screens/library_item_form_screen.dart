import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/net_image.dart';
import '../data/library_item_model.dart';
import '../data/library_repository.dart';

/// نموذج إضافة/تعديل كتاب في المكتبة الخدمية.
class LibraryItemFormScreen extends StatefulWidget {
  const LibraryItemFormScreen({super.key, this.editId});

  final int? editId;

  @override
  State<LibraryItemFormScreen> createState() => _LibraryItemFormScreenState();
}

class _LibraryItemFormScreenState extends State<LibraryItemFormScreen> {
  final LibraryRepository _repo = LibraryRepository();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _author = TextEditingController();
  final TextEditingController _stage = TextEditingController();
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  String _kind = 'book'; // book | memo | other
  String _availability = 'borrow'; // borrow | sale | both
  String _status = 'available'; // available | unavailable (تعديل فقط)
  String? _imagePath; // صورة جديدة مختارة من الجهاز
  String? _existingImage; // صورة موجودة على السيرفر (عرض فقط في التعديل)

  bool _loading = false;
  bool _loadingItem = false;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingItem = true);
    try {
      final LibraryItem item = await _repo.getById(widget.editId!);
      if (!mounted) return;
      setState(() {
        _title.text = item.title;
        _author.text = item.author;
        _stage.text = item.stage ?? '';
        _subject.text = item.subject ?? '';
        _price.text = item.price?.toString() ?? '';
        _phone.text = item.phone ?? '';
        _notes.text = item.notes ?? '';
        _kind = item.kind;
        _status = item.status;
        _existingImage = item.image;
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
    if (file != null) setState(() => _imagePath = file.path);
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      final num? price =
          _price.text.trim().isEmpty ? null : double.tryParse(_price.text.trim());
      if (widget.editId == null) {
        await _repo.create(
          title: _title.text.trim(),
          kind: _kind,
          availability: _availability,
          author: _author.text.trim(),
          stage: _stage.text.trim(),
          subject: _subject.text.trim(),
          price: price,
          phone: _phone.text.trim(),
          notes: _notes.text.trim(),
          imagePath: _imagePath,
        );
      } else {
        await _repo.update(
          widget.editId!,
          title: _title.text.trim(),
          kind: _kind,
          availability: _availability,
          author: _author.text.trim(),
          stage: _stage.text.trim(),
          subject: _subject.text.trim(),
          price: price,
          phone: _phone.text.trim(),
          notes: _notes.text.trim(),
          status: _status,
          imagePath: _imagePath,
        );
      }
      if (!mounted) return;
      showAppSnack(context, widget.editId == null ? 'تم إضافة الكتاب' : 'تم حفظ التعديلات');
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
      appBar: AppBar(title: Text(widget.editId == null ? 'إضافة كتاب' : 'تعديل الكتاب')),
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
                      label: 'عنوان الكتاب',
                      hint: 'مثال: كتاب التاريخ - أولى ثانوي',
                      prefixIcon: Icons.title_rounded,
                      validator: (String? v) => validateRequired(v, field: 'عنوان الكتاب'),
                    ),
                    const SizedBox(height: 16),
                    Text('النوع', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('كتب'),
                          selected: _kind == 'book',
                          onSelected: (bool s) => setState(() => _kind = 'book'),
                        ),
                        ChoiceChip(
                          label: const Text('مذكرات'),
                          selected: _kind == 'memo',
                          onSelected: (bool s) => setState(() => _kind = 'memo'),
                        ),
                        ChoiceChip(
                          label: const Text('أخرى'),
                          selected: _kind == 'other',
                          onSelected: (bool s) => setState(() => _kind = 'other'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('التوفر', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('استعارة'),
                          selected: _availability == 'borrow',
                          onSelected: (bool s) => setState(() => _availability = 'borrow'),
                        ),
                        ChoiceChip(
                          label: const Text('بيع'),
                          selected: _availability == 'sale',
                          onSelected: (bool s) => setState(() => _availability = 'sale'),
                        ),
                        ChoiceChip(
                          label: const Text('استعارة وبيع'),
                          selected: _availability == 'both',
                          onSelected: (bool s) => setState(() => _availability = 'both'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _author,
                      label: 'المؤلف (اختياري)',
                      hint: 'اسم المؤلف',
                      prefixIcon: Icons.person_rounded,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            controller: _stage,
                            label: 'المرحلة الدراسية (اختياري)',
                            hint: 'مثال: أولى ثانوي',
                            prefixIcon: Icons.school_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _subject,
                            label: 'المادة (اختياري)',
                            hint: 'مثال: تاريخ',
                            prefixIcon: Icons.subject_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            controller: _price,
                            label: 'السعر (اختياري)',
                            hint: 'مثال: 150',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textDirection: TextDirection.ltr,
                            validator: validateNumeric,
                          ),
                        ),
                        const SizedBox(width: 12),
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
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _notes,
                      label: 'ملاحظات (اختياري)',
                      hint: 'مثال: الكتاب بحالة جيدة جدًا',
                      maxLines: 3,
                    ),
                    if (widget.editId != null) ...<Widget>[
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _status == 'available',
                        onChanged: (bool v) => setState(() => _status = v ? 'available' : 'unavailable'),
                        title: const Text('متاح'),
                        subtitle: Text(_status == 'available' ? 'متاح للاستعارة أو البيع' : 'غير متاح حاليًا'),
                        secondary: Icon(
                          _status == 'available' ? Icons.check_circle_rounded : Icons.do_not_disturb_on_rounded,
                          size: 22,
                          color: _status == 'available' ? AppColors.success : AppColors.danger,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text('صورة الغلاف (اختياري)', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickImage,
                      child: _imagePath != null
                          ? Stack(
                              children: <Widget>[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    File(_imagePath!),
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _imagePath = null),
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close_rounded,
                                          size: 15, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : _existingImage != null
                              ? Stack(
                                  children: <Widget>[
                                    NetImage(
                                      url: _existingImage,
                                      width: double.infinity,
                                      height: 160,
                                      radius: 14,
                                    ),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.add_photo_alternate_rounded,
                                            size: 15, color: Colors.white),
                                      ),
                                    ),
                                  ],
                                )
                              : Container(
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.07),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Icon(Icons.add_photo_alternate_rounded,
                                          size: 30, color: AppColors.accent),
                                      SizedBox(height: 6),
                                      Text('اختيار صورة'),
                                    ],
                                  ),
                                ),
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: widget.editId == null ? 'إضافة الكتاب' : 'حفظ التعديلات',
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
