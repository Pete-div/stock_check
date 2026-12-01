import 'package:boldtron_driver/_lib.dart';

/// "Enter the verification code" – 6-digit reset code.
class VerifyIdentityScreen extends ConsumerStatefulWidget {
  const VerifyIdentityScreen({super.key});

  @override
  ConsumerState<VerifyIdentityScreen> createState() =>
      _VerifyIdentityScreenState();
}

class _VerifyIdentityScreenState extends ConsumerState<VerifyIdentityScreen> {
  static const _codeLength = 6;
  static const _resendSeconds = 60;

  final _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _resendSeconds;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      if (mounted) setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != _codeLength) {
      NotificationUtil.toast('Enter the 6-digit code', type: ToastType.warning);
      return;
    }
    final ok = await ref.read(authControllerProvider).verifyResetCode(_code.text);
    if (!ok || !mounted) return;
    Constant.sendToNext(context, Routes.createNewPasswordRoute);
  }

  Future<void> _resend() async {
    final ok = await ref.read(authControllerProvider).resendResetCode();
    if (ok) _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    return BoldScaffold(
      title: 'Verify Identity',
      showDecor: false,
      bottom: AppButton(
        text: 'Verify',
        isLoading: auth.isBusy,
        loadingText: 'Verifying...',
        onTap: _verify,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const YMargin(12),
          ScreenHeader(
            title: 'Enter the verification code',
            subtitle: auth.resetIdentifier.isEmpty
                ? 'We sent a 6-digit code to your registered contact.'
                : 'We sent a 6-digit code to ${auth.resetIdentifier}.',
          ),
          const YMargin(28),
          PinInput(
            pinController: _code,
            length: _codeLength,
            onCompleted: (_) => _verify(),
          ),
          const YMargin(18),
          Center(
            child: _secondsLeft > 0
                ? BoldText(
                    'Resend code in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                    size: 12,
                    color: AppColor.muted,
                  )
                : AuthFooterPrompt(
                    question: "Didn't get the code?",
                    action: 'Resend',
                    onTap: _resend,
                  ),
          ),
        ],
      ),
    );
  }
}
