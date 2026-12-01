import 'package:stock_check/_lib.dart';

class CreateNewPasswordScreen extends ConsumerStatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  ConsumerState<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState
    extends ConsumerState<CreateNewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authViewModelProvider)
        .resetPassword(_password.text);
    if (ok && mounted) {
      Constant.sendToReplacementNext(context, Routes.passwordUpdated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: AuthScaffold(
          icon: CupertinoIcons.lock_shield,
          title: 'Choose a new password',
          subtitle: 'Use at least 8 characters.',
          children: [
            AppTextField(
              label: 'New password',
              controller: _password,
              obscure: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: AppValidators.password,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Confirm new password',
              controller: _confirm,
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: AppValidators.confirmPassword(() => _password.text),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Update password', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
