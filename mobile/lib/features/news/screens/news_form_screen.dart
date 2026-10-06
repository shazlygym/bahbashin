import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/news_repository.dart';

/// نموذج إضافة/تعديل خبر (أدمن فقط).
class NewsFormScreen extends StatefulWidget {
  const NewsFormScreen({super.key, this.editId});

  final int? editId;

  @override
  State<NewsFormScreen> createState() => _NewsFormScreenState();
}

class _NewsFormScreenState extends State<NewsFormScreen> {
  final NewsRepository _repo = NewsRepository();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _body = TextEditingController();
  bool _pinned = false;
  bool _loading = false;
  bool _loadingItem = false;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingItem = true);
    try {
      final dynamic news = await _repo.getById(widget.editId!);
      if (!mounted) return;
      setState(() {
        _title.text = news.title;
        _body.text = news.body;
        _pinned = news.isPinned;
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
      if (widget.editId == null) {
        await _repo.create(
          title: _title.text.trim(),
          body: _body.text.trim(),
          isPinned: _pinned,
          imagePath: _imagePath,
        );
      } else {
        await _repo.update(
          widget.editId!,
          title: _title.text.trim(),
          body: _body.text.trim(),
          isPinned: _pinned,
          imagePath: _imagePath,
        );
      }
      if (!mounted) return;
      showAppSnack(context, 'تم حفظ الخبر');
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
      appBar: AppBar(title: Text(widget.editId == null ? 'خبر جديد' : 'تعديل الخبر')),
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
                      label: 'عنوان الخبر',
                      hint: 'مثال: افتتاح مشروع جديد',
                      prefixIcon: Icons.title_rounded,
                      validator: (String? v) => validateRequired(v, field: 'عنوان الخبر'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _body,
                      label: 'نص الخبر',
                      hint: 'اكتب تفاصيل الخبر...',
                      maxLines: 8,
                      validator: (String? v) => validateRequired(v, field: 'نص الخبر'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _pinned,
                      onChanged: (bool v) => setState(() => _pinned = v),
                      title: const Text('تثبيت الخبر في الأول'),
                      secondary: const Icon(Icons.push_pin_rounded, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text('صورة الغلاف (اختياري)',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickImage,
                      child: _imagePath == null
                          ? Container(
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
                            )
                          : Stack(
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
                            ),
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: widget.editId == null ? 'نشر الخبر' : 'حفظ التعديلات',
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
