import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../media/poster_picker.dart';
import '../models/student_profile.dart';
import '../storage/semester_store.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.store,
    required this.copy,
    required this.picker,
  });
  final SemesterStore store;
  final SemesterCopy copy;
  final PosterPicker picker;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.store.profile.name);
  late final _field = TextEditingController(
    text: widget.store.profile.fieldOfStudy,
  );
  late final _faculty = TextEditingController(
    text: widget.store.profile.faculty,
  );
  late final _number = TextEditingController(
    text: widget.store.profile.studentNumber,
  );
  late Uint8List? _image = widget.store.profile.image;
  bool _busy = false;
  String? _error;
  SemesterCopy get copy => widget.copy;

  @override
  void dispose() {
    for (final controller in [_name, _field, _faculty, _number]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _selectImage() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final image = await widget.picker.pick();
      if (mounted && image != null) setState(() => _image = image);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = copy.choose(
            'انتخاب تصویر انجام نشد. دوباره تلاش کنید.',
            'Could not select the image. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.store.updateProfile(
        StudentProfile(
          name: _name.text.trim(),
          fieldOfStudy: _field.text.trim(),
          faculty: _faculty.text.trim(),
          studentNumber: _number.text.trim(),
          image: _image,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _error = copy.saveError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _input(
    String key,
    String label,
    TextEditingController controller, {
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey(key),
      controller: controller,
      enabled: !_busy,
      decoration: InputDecoration(labelText: label),
      validator: (value) => required && (value == null || value.trim().isEmpty)
          ? copy.choose('این فیلد الزامی است', 'This field is required')
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(copy.choose('ویرایش پروفایل', 'Edit Profile')),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_image != null)
                    Center(
                      child: ClipOval(
                        child: Image.memory(
                          _image!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              const Icon(Icons.person_outline, size: 72),
                        ),
                      ),
                    ),
                  TextButton.icon(
                    key: const ValueKey('profile-image'),
                    onPressed: _busy ? null : _selectImage,
                    icon: const Icon(Icons.photo_outlined),
                    label: Text(copy.choose('انتخاب تصویر', 'Choose image')),
                  ),
                  if (_image != null)
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _image = null),
                      child: Text(copy.choose('حذف تصویر', 'Remove image')),
                    ),
                  _input('profile-name', copy.choose('نام', 'Name'), _name),
                  _input(
                    'profile-field',
                    copy.choose('رشته تحصیلی', 'Field of study'),
                    _field,
                  ),
                  _input(
                    'profile-faculty',
                    copy.choose('دانشکده', 'Faculty'),
                    _faculty,
                  ),
                  _input(
                    'profile-number',
                    copy.choose(
                      'شماره دانشجویی (اختیاری)',
                      'Student number (optional)',
                    ),
                    _number,
                    required: false,
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      key: const ValueKey('profile-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (_busy) const LinearProgressIndicator(),
                  FilledButton(
                    key: const ValueKey('profile-save'),
                    onPressed: _busy ? null : _save,
                    child: Text(copy.choose('ذخیره', 'Save')),
                  ),
                  TextButton(
                    key: const ValueKey('profile-cancel'),
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    child: Text(copy.choose('انصراف', 'Cancel')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
