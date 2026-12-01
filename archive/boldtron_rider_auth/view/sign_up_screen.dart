import 'package:boldtron_driver/_lib.dart';

/// "Create your rider account".
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agreed = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      NotificationUtil.toast(
        'Please accept the Terms of Service to continue',
        type: ToastType.warning,
      );
      return;
    }
    final ok = await ref
        .read(authControllerProvider)
        .createAccount(
          fullName: _name.text,
          phone: _phone.text,
          email: _email.text,
          password: _password.text,
        );
    if (!ok || !mounted) return;
    Constant.sendToNext(context, Routes.riderTypeRoute);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(authControllerProvider.select((vm) => vm.isBusy));
    const gap = YMargin(16);

    return BoldScaffold(
      title: 'Create Account',
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YMargin(12),
            const ScreenHeader(
              title: 'Create your rider account',
              subtitle: 'Start your application to ride with Boldtron.',
            ),
            const YMargin(24),
            CustomTextFieldWidget(
              controller: _name,
              labelText: 'Full name',
              hintText: 'Victoria Oluwaseun',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: AppValidators.fullName,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _phone,
              labelText: 'Phone number',
              hintText: '+234 803 000 0000',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: AppValidators.phone,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _email,
              labelText: 'Email address',
              hintText: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: AppValidators.email,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _password,
              labelText: 'Password',
              hintText: 'Create a strong password',
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: AppValidators.password,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _confirm,
              labelText: 'Confirm password',
              hintText: 'Confirm your password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: AppValidators.confirmPassword(() => _password.text),
            ),
            const YMargin(18),
            AppCheckbox(
              value: _agreed,
              onChanged: (v) => setState(() => _agreed = v),
              child: const Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontFamily: Constant.fontsFamily,
                    fontSize: 11,
                    color: AppColor.muted,
                  ),
                  children: [
                    TextSpan(text: "I agree to Boldtron's "),
                    TextSpan(
                      text: 'Terms of Service',
                      style: TextStyle(
                        color: AppColor.blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: TextStyle(
                        color: AppColor.blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const YMargin(24),
            AppButton(
              text: 'Continue',
              isLoading: isBusy,
              loadingText: 'Creating account...',
              onTap: _submit,
            ),
            const YMargin(18),
            AuthFooterPrompt(
              question: 'Already have an account?',
              action: 'Sign In',
              onTap: () =>
                  Navigator.pushReplacementNamed(context, Routes.loginRoute),
            ),
            const YMargin(24),
          ],
        ),
      ),
    );
  }
}
