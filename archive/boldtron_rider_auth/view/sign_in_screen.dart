import 'package:boldtron_driver/_lib.dart';

/// "Welcome back, rider".
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _prefillRemembered();
  }

  Future<void> _prefillRemembered() async {
    final saved = await ref.read(authControllerProvider).rememberedCredentials();
    if (!mounted || saved == null) return;
    setState(() {
      _phone.text = saved.phone;
      _password.text = saved.password;
      _rememberMe = true;
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider)
        .login(
          phone: _phone.text,
          password: _password.text,
          rememberMe: _rememberMe,
        );
    if (!ok || !mounted) return;
    Constant.sendToAndClear(context, Routes.dashboardRoute);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(authControllerProvider.select((vm) => vm.isBusy));
    final canPop = Navigator.of(context).canPop();

    return BoldScaffold(
      showBack: canPop,
      showDecor: false,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YMargin(8),
            const BrandLogo(),
            const YMargin(24),
            const ScreenHeader(
              title: 'Welcome back, rider',
              subtitle: 'Sign in to start managing your deliveries.',
            ),
            const YMargin(24),
            CustomTextFieldWidget(
              controller: _phone,
              labelText: 'Phone number',
              hintText: '+234 000 000 0000',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: AppValidators.phone,
            ),
            const YMargin(18),
            CustomTextFieldWidget(
              controller: _password,
              labelText: 'Password',
              hintText: 'Enter password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => AppValidators.required(v, 'Password'),
            ),
            const YMargin(14),
            Row(
              children: [
                Expanded(
                  child: AppCheckbox(
                    value: _rememberMe,
                    label: 'Remember me',
                    onChanged: (v) => setState(() => _rememberMe = v),
                  ),
                ),
                LinkText(
                  'Forgot Password?',
                  size: 12,
                  onTap: () =>
                      Constant.sendToNext(context, Routes.forgetPasswordRoute),
                ),
              ],
            ),
            const YMargin(36),
            AppButton(
              text: 'Sign In',
              isLoading: isBusy,
              loadingText: 'Signing in...',
              onTap: _submit,
            ),
            const YMargin(20),
            AuthFooterPrompt(
              question: 'New to Boldtron?',
              action: 'Create account',
              onTap: () => Constant.sendToNext(context, Routes.signUpRoute),
            ),
            const YMargin(24),
          ],
        ),
      ),
    );
  }
}
