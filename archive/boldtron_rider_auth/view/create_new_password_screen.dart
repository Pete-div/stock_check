import 'package:boldtron_driver/_lib.dart';

/// "Create a new password".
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
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider)
        .resetPassword(_password.text);
    if (!ok || !mounted) return;
    Constant.sendToAndClear(context, Routes.passwordUpdatedRoute);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(authControllerProvider.select((vm) => vm.isBusy));

    return BoldScaffold(
      title: 'Reset Password',
      showDecor: false,
      bottom: AppButton(
        text: 'Update Password',
        isLoading: isBusy,
        loadingText: 'Updating...',
        onTap: _submit,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YMargin(12),
            const ScreenHeader(
              title: 'Create a new password',
              subtitle: "Use a strong password you haven't used before.",
            ),
            const YMargin(24),
            CustomTextFieldWidget(
              controller: _password,
              labelText: 'New password',
              hintText: 'Enter new password',
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: AppValidators.password,
            ),
            const YMargin(18),
            CustomTextFieldWidget(
              controller: _confirm,
              labelText: 'Confirm password',
              hintText: 'Re-enter new password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: AppValidators.confirmPassword(() => _password.text),
            ),
            const YMargin(14),
            const BoldText.subtitle('Use at least 8 characters', size: 11),
          ],
        ),
      ),
    );
  }
}
