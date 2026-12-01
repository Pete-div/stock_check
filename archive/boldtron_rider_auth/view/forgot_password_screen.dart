import 'package:boldtron_driver/_lib.dart';

/// "Reset your password" – asks for email or phone.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider)
        .sendResetCode(_identifier.text);
    if (!ok || !mounted) return;
    Constant.sendToNext(context, Routes.verifyIdentityRoute);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(authControllerProvider.select((vm) => vm.isBusy));

    return BoldScaffold(
      title: 'Forgot Password',
      showDecor: false,
      bottom: AppButton(
        text: 'Continue',
        isLoading: isBusy,
        loadingText: 'Sending code...',
        onTap: _submit,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YMargin(12),
            const ScreenHeader(
              title: 'Reset your password',
              subtitle:
                  'Enter the email or phone number linked to your rider account.',
            ),
            const YMargin(24),
            CustomTextFieldWidget(
              controller: _identifier,
              labelText: 'Email or phone number',
              hintText: 'Enter email or phone',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: AppValidators.emailOrPhone,
            ),
            const YMargin(14),
            const FieldHint(
              "We'll send a 6-digit reset code.",
              icon: Icons.verified_user_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
