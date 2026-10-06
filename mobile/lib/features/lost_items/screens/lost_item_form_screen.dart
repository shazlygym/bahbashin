import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/attachment_info.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/net_image.dart';
import '../data/lost_item_model.dart';
import '../data/lost_items_repository.dart';

/// نموذج إضافة/تعديل إعلان مفقودات مع صور متعددة.
class LostItemFormScreen extends StatefulWidget {
  const LostItemFormScreen({super.key, this.editId});

  final int? editId;

  @override
  State<LostItemFormScreen> createState() => _LostItemFormScreenState();
}

class _LostItemFormScreenState extends State<LostItemFormScreen> {
  final LostItemsRepository _repo = LostItemsRepository();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _place = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _lostDateDisplay = TextEditingController();

  String _type = 'lost'; // lost | found
  String _kind = 'item'; // item | animal
  String? _lostDate; // Y-m-d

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
    if (widget.editId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingItem = true);
    try {
      final LostItem item = await _repo.getById(widget.editId!);
      if (!mounted) return;
      setState(() {
        _title.text = item.title;
        _description.text = item.description;
        _place.text = item.place ?? '';
        _phone.text = item.phone ?? '';
        _type = item.type;
        _kind = item.kind;
        _lostDate = item.lostDate;
        _lostDateDisplay.text = Formatters.simpleDate(item.lostDate);
        _existingImages
          ..clear()
          ..addAll(item.images);
        _loadingItem = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingItem = false);
      showAppSnack(context, e.message, error: true);
    }
  }

  Future<void> _pickLostDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_lostDate ?? '') ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    final String formatted =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      _lostDate = formatted;
      _lostDateDisplay.text = Formatters.simpleDate(formatted);
    });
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
          type: _type,
          kind: _kind,
          title: _title.text.trim(),
          description: _description.text.trim(),
          place: _place.text.trim(),
          lostDate: _lostDate,
          phone: _phone.text.trim(),
          imagePaths: _newImages,
        );
      } else {
        await _repo.update(
          widget.editId!,
          type: _type,
          kind: _kind,
          title: _title.text.trim(),
          description: _description.text.trim(),
          place: _place.text.trim(),
          lostDate: _lostDate,
          phone: _phone.text.trim(),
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
                    Text('نوع الإعلان', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const <ButtonSegment<String>>[
                        ButtonSegment<String>(
                          value: 'lost',
                          label: Text('مفقود'),
                          icon: Icon(Icons.search_rounded, size: 18),
                        ),
                        ButtonSegment<String>(
                          value: 'found',
                          label: Text('معاين'),
                          icon: Icon(Icons.visibility_rounded, size: 18),
                        ),
                      ],
                      selected: <String>{_type},
                      onSelectionChanged: (Set<String> s) => setState(() => _type = s.first),
                    ),
                    const SizedBox(height: 16),
                    Text('الصنف', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const <ButtonSegment<String>>[
                        ButtonSegment<String>(
                          value: 'item',
                          label: Text('شيء'),
                          icon: Icon(Icons.inventory_2_rounded, size: 18),
                        ),
                        ButtonSegment<String>(
                          value: 'animal',
                          label: Text('حيوان'),
                          icon: Icon(Icons.pets_rounded, size: 18),
                        ),
                      ],
                      selected: <String>{_kind},
                      onSelectionChanged: (Set<String> s) => setState(() => _kind = s.first),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _title,
                      label: 'العنوان',
                      hint: 'مثال: عايز أقوّس ضاعت من جنب المسجد',
                      prefixIcon: Icons.title_rounded,
                      validator: (String? v) => validateRequired(v, field: 'العنوان'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _description,
                      label: 'التفاصيل',
                      hint: 'اكتب وصف الشيء أو الحيوان ومكان ضياعه...',
                      maxLines: 5,
                      validator: (String? v) => validateRequired(v, field: 'التفاصيل'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            controller: _place,
                            label: 'المكان (اختياري)',
                            hint: 'مثال: جنب المدرسة',
                            prefixIcon: Icons.location_on_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _LostDateField(
                            controller: _lostDateDisplay,
                            onTap: _pickLostDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phone,
                      label: 'رقم للتواصل (اختياري)',
                      hint: '01xxxxxxxxx',
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      prefixIcon: Icons.phone_rounded,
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

/// حقل تاريخ للقراءة فقط بيفتح منتقي التاريخ.
class _LostDateField extends StatelessWidget {
  const _LostDateField({required this.controller, required this.onTap});

  final TextEditingController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 6, right: 4),
          child: Text(
            'التاريخ (اختياري)',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13.5),
          ),
        ),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          decoration: const InputDecoration(
            hintText: 'اختر التاريخ',
            prefixIcon: Icon(Icons.calendar_month_rounded, size: 20),
          ),
        ),
      ],
    );
  }
}
