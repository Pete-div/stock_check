import 'package:stock_check/_lib.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _email,
      _phone,
      _password,
      _confirm,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authViewModelProvider)
        .register(
          RegisterRequest(
            firstName: _firstName.text,
            lastName: _lastName.text,
            email: _email.text,
            phoneNumber: _phone.text,
            password: _password.text,
          ),
        );
    if (ok && mounted) Constant.backToPrev(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: AuthScaffold(
          title: 'Create your account',
          subtitle:
              'Free. Follow up to 10 companies and never miss a qualification date.',
          footer: AuthFooterPrompt(
            prompt: 'Already have an account?',
            action: 'Sign in',
            onTap: () => Constant.sendToReplacementNext(context, Routes.signIn),
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'First name',
                    controller: _firstName,
                    autofillHints: const [AutofillHints.givenName],
                    validator: (v) => AppValidators.required(v, 'First name'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Last name',
                    controller: _lastName,
                    autofillHints: const [AutofillHints.familyName],
                    validator: (v) => AppValidators.required(v, 'Last name'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
              label: 'Phone number',
              controller: _phone,
              hint: '0803 000 0000',
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: AppValidators.phone,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              controller: _password,
              obscure: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: AppValidators.password,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Confirm password',
              controller: _confirm,
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: AppValidators.confirmPassword(() => _password.text),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 14),
            Text(
              'By creating an account you agree that ${AppInfo.name} is for '
              'education only and does not give investment advice.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: p.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Create account', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
