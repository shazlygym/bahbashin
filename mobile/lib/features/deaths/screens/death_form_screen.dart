import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/death_model.dart';
import '../data/death_repository.dart';

/// نموذج إضافة/تعديل إعلان وفاة.
class DeathFormScreen extends StatefulWidget {
  const DeathFormScreen({super.key, this.editId});

  final int? editId;

  @override
  State<DeathFormScreen> createState() => _DeathFormScreenState();
}

class _DeathFormScreenState extends State<DeathFormScreen> {
  final DeathRepository _repo = DeathRepository();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _deceasedName = TextEditingController();
  final TextEditingController _age = TextEditingController();
  final TextEditingController _deathDate = TextEditingController();
  final TextEditingController _funeralTime = TextEditingController();
  final TextEditingController _funeralMosque = TextEditingController();
  final TextEditingController _burialPlace = TextEditingController();
  final TextEditingController _condolencePlace = TextEditingController();
  final TextEditingController _condolenceFrom = TextEditingController();
  final TextEditingController _condolenceTo = TextEditingController();
  final TextEditingController _familyNote = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  bool _loading = false;
  bool _loadingItem = false;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) _loadExisting();
  }

  @override
  void dispose() {
    _deceasedName.dispose();
    _age.dispose();
    _deathDate.dispose();
    _funeralTime.dispose();
    _funeralMosque.dispose();
    _burialPlace.dispose();
    _condolencePlace.dispose();
    _condolenceFrom.dispose();
    _condolenceTo.dispose();
    _familyNote.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingItem = true);
    try {
      final Death d = await _repo.getById(widget.editId!);
      if (!mounted) return;
      setState(() {
        _deceasedName.text = d.deceasedName;
        _age.text = d.age?.toString() ?? '';
        _deathDate.text = d.deathDate ?? '';
        _funeralTime.text = d.funeralTime ?? '';
        _funeralMosque.text = d.funeralMosque ?? '';
        _burialPlace.text = d.burialPlace ?? '';
        _condolencePlace.text = d.condolencePlace ?? '';
        _condolenceFrom.text = d.condolenceFrom ?? '';
        _condolenceTo.text = d.condolenceTo ?? '';
        _familyNote.text = d.familyNote ?? '';
        _notes.text = d.notes ?? '';
        _loadingItem = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingItem = false);
      showAppSnack(context, e.message, error: true);
    }
  }

  /// يبني البيانات المرسلة: الحقول الفاضية بتتساب خالص.
  Map<String, dynamic> _buildData() {
    return <String, dynamic>{
      'deceased_name': _deceasedName.text.trim(),
      if (_age.text.trim().isNotEmpty) 'age': int.tryParse(_age.text.trim()),
      if (_deathDate.text.trim().isNotEmpty) 'death_date': _deathDate.text.trim(),
      if (_funeralTime.text.trim().isNotEmpty) 'funeral_time': _funeralTime.text.trim(),
      if (_funeralMosque.text.trim().isNotEmpty) 'funeral_mosque': _funeralMosque.text.trim(),
      if (_burialPlace.text.trim().isNotEmpty) 'burial_place': _burialPlace.text.trim(),
      if (_condolencePlace.text.trim().isNotEmpty)
        'condolence_place': _condolencePlace.text.trim(),
      if (_condolenceFrom.text.trim().isNotEmpty)
        'condolence_from': _condolenceFrom.text.trim(),
      if (_condolenceTo.text.trim().isNotEmpty) 'condolence_to': _condolenceTo.text.trim(),
      if (_familyNote.text.trim().isNotEmpty) 'family_note': _familyNote.text.trim(),
      if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
    };
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      if (widget.editId == null) {
        await _repo.create(_buildData());
      } else {
        await _repo.update(widget.editId!, _buildData());
      }
      if (!mounted) return;
      showAppSnack(context, widget.editId == null ? 'تم نشر إعلان الوفاة' : 'تم حفظ التعديلات');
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
      appBar: AppBar(
        title: Text(widget.editId == null ? 'إعلان وفاة' : 'تعديل إعلان الوفاة'),
      ),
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
                      controller: _deceasedName,
                      label: 'اسم المتوفى',
                      hint: 'اكتب اسم المتوفى رحمه الله',
                      prefixIcon: Icons.person_rounded,
                      validator: (String? v) => validateRequired(v, field: 'اسم المتوفى'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppTextField(
                            controller: _age,
                            label: 'العمر (اختياري)',
                            hint: 'مثال: 70',
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            validator: (String? v) => validateNumeric(v, field: 'العمر'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateField(label: 'تاريخ الوفاة', controller: _deathDate),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _funeralTime,
                      label: 'وقت الجنازة (اختياري)',
                      hint: 'مثال: بعد صلاة العصر',
                      prefixIcon: Icons.schedule_rounded,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _funeralMosque,
                      label: 'مسجد الجنازة (اختياري)',
                      hint: 'مثال: مسجد القرية الكبير',
                      prefixIcon: Icons.mosque_rounded,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _burialPlace,
                      label: 'مكان الدفن (اختياري)',
                      hint: 'مثال: مقبرة القرية',
                      prefixIcon: Icons.location_on_rounded,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _condolencePlace,
                      label: 'مكان العزاء (اختياري)',
                      hint: 'مثال: منزل الأسرة',
                      prefixIcon: Icons.home_rounded,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: _DateField(
                            label: 'العزاء من (اختياري)',
                            controller: _condolenceFrom,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateField(
                            label: 'العزاء إلى (اختياري)',
                            controller: _condolenceTo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _familyNote,
                      label: 'بيان الأسرة (اختياري)',
                      hint: 'كلمة من الأسرة...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _notes,
                      label: 'ملاحظات (اختياري)',
                      hint: 'أي تفاصيل إضافية...',
                      maxLines: 3,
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

/// حقل تاريخ للقراءة فقط بيفتح منتقي التاريخ ويخزن القيمة بصيغة yyyy-MM-dd.
class _DateField extends StatefulWidget {
  const _DateField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  Future<void> _pick() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(widget.controller.text) ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null || !mounted) return;
    setState(() {
      widget.controller.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    // AbsorbPointer يمنع الكيبورد ويخلي الضربة تفتح منتقي التاريخ بس.
    return GestureDetector(
      onTap: _pick,
      child: AbsorbPointer(
        child: AppTextField(
          controller: widget.controller,
          label: widget.label,
          hint: 'اختر التاريخ',
          prefixIcon: Icons.calendar_month_rounded,
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}
