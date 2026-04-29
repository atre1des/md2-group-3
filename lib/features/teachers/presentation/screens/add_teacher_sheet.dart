import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/utils/validators.dart';
import 'package:unirate/features/auth/presentation/providers/auth_notifier.dart';
import 'package:unirate/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:unirate/shared/widgets/app_button.dart';
import 'package:unirate/shared/widgets/app_text_field.dart';

class AddTeacherSheet extends ConsumerStatefulWidget {
  const AddTeacherSheet({super.key});

  @override
  ConsumerState<AddTeacherSheet> createState() => _AddTeacherSheetState();
}

class _AddTeacherSheetState extends ConsumerState<AddTeacherSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _uniCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _uniCtrl.dispose();
    _deptCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(currentUserProvider)?.uid ?? '';
    final success = await ref.read(addTeacherNotifierProvider.notifier).addTeacher(
          name: _nameCtrl.text.trim(),
          university: _uniCtrl.text.trim(),
          department: _deptCtrl.text.trim(),
          uid: uid,
        );
    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addTeacherNotifierProvider);
    final isLoading = state is AsyncLoading;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24, 24, 24, MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Professor', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            AppTextField(label: 'Full Name', controller: _nameCtrl, validator: (v) => Validators.required(v, field: 'Name'), textInputAction: TextInputAction.next),
            const SizedBox(height: 16),
            AppTextField(label: 'University', controller: _uniCtrl, validator: (v) => Validators.required(v, field: 'University'), textInputAction: TextInputAction.next),
            const SizedBox(height: 16),
            AppTextField(label: 'Department', controller: _deptCtrl, validator: (v) => Validators.required(v, field: 'Department'), textInputAction: TextInputAction.done, onSubmitted: (_) => _submit()),
            const SizedBox(height: 24),
            AppButtonFull(label: 'Add Professor', isLoading: isLoading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
