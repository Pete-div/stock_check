import 'package:boldtron_driver/_lib.dart';

/// "Verify your Boldtron rider assignment" – fleet riders enter their code.
class FleetAssignmentScreen extends ConsumerStatefulWidget {
  const FleetAssignmentScreen({super.key});

  @override
  ConsumerState<FleetAssignmentScreen> createState() =>
      _FleetAssignmentScreenState();
}

class _FleetAssignmentScreenState extends ConsumerState<FleetAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authControllerProvider).verifyFleetCode(_code.text);
    if (!ok || !mounted) return;
    Constant.sendToNext(context, Routes.confirmDetailsRoute);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(authControllerProvider.select((vm) => vm.isBusy));

    return BoldScaffold(
      title: 'Fleet Assignment',
      showDecor: false,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YMargin(12),
            const ScreenHeader(
              title: 'Verify your Boldtron rider assignment',
              subtitle:
                  'Enter the code provided by Boldtron to confirm your rider '
                  'and motorcycle assignment.',
            ),
            const YMargin(24),
            CustomTextFieldWidget(
              controller: _code,
              labelText: 'Invitation code / Rider code',
              hintText: 'Enter rider code',
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _verify(),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Enter the code from Boldtron';
                if (value.length < 4) return 'This code looks too short';
                return null;
              },
            ),
            const YMargin(14),
            const FieldHint(
              'This flexible code method may be adjusted by Boldtron '
              'operations later.',
            ),
            const YMargin(28),
            AppButton(
              text: 'Verify',
              isLoading: isBusy,
              loadingText: 'Verifying...',
              onTap: _verify,
            ),
          ],
        ),
      ),
    );
  }
}
