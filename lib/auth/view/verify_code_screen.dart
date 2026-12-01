import 'package:stock_check/_lib.dart';

class VerifyCodeScreen extends ConsumerStatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  ConsumerState<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends ConsumerState<VerifyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length == 6 ? null : 'Enter the 6-digit code';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authViewModelProvider)
        .verifyResetCode(_code.text);
    if (ok && mounted) {
      Constant.sendToReplacementNext(context, Routes.createNewPassword);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(authViewModelProvider);
    final p = Palette.of(context);
    return Form(
      key: _formKey,
      child: AuthScaffold(
        icon: CupertinoIcons.envelope_open,
        title: 'Check your email',
        subtitle: vm.resetEmail.isEmpty
            ? 'Enter the 6-digit code we sent you.'
            : 'Enter the 6-digit code we sent to ${vm.resetEmail}.',
        children: [
          AppTextField(
            label: 'Code',
            controller: _code,
            hint: '••••••',
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            maxLength: 6,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              letterSpacing: 12,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
            validator: _validate,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: vm.resetEmail.isEmpty
                  ? null
                  : () => ref
                        .read(authViewModelProvider)
                        .forgotPassword(vm.resetEmail),
              child: Text(
                'Resend code',
                style: TextStyle(fontWeight: FontWeight.w600, color: p.accent),
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Verify', onPressed: _submit),
        ],
      ),
    );
  }
}
