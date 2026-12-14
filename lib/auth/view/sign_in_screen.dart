import 'package:stock_check/_lib.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authViewModelProvider)
        .login(LoginRequest(email: _email.text, password: _password.text));
    if (ok && mounted) Constant.backToPrev(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: AuthScaffold(
          title: 'Welcome back',
          subtitle:
              'Sign in to follow companies and get dividend and results alerts.',
          footer: AuthFooterPrompt(
            prompt: "Don't have an account?",
            action: 'Create one',
            onTap: () => Constant.sendToReplacementNext(context, Routes.signUp),
          ),
          children: [
            AppTextField(
              label: 'Email address',
              controller: _email,
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: AppValidators.email,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              controller: _password,
              obscure: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: (v) => AppValidators.required(v, 'Password'),
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Constant.sendToNext(context, Routes.forgotPassword),
                child: Text(
                  'Forgot password?',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: p.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: 'Sign in', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
