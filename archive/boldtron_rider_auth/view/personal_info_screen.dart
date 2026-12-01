import 'package:boldtron_driver/_lib.dart';

/// Step 1 – "Tell us about yourself" (own-bike riders).
class PersonalInfoScreen extends ConsumerStatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  ConsumerState<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends ConsumerState<PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final RiderProfile _profile = ref.read(authControllerProvider).profile;
  late final _name = TextEditingController(text: _profile.fullName);
  late final _phone = TextEditingController(text: _profile.phone);
  late final _email = TextEditingController(text: _profile.email);
  late final _address = TextEditingController(text: _profile.address);
  late final _city = TextEditingController(text: _profile.city);
  late String? _state = _profile.state.isEmpty ? null : _profile.state;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(authControllerProvider)
        .savePersonalInfo(
          fullName: _name.text,
          phone: _phone.text,
          email: _email.text,
          address: _address.text,
          city: _city.text,
          state: _state!,
        );
    Constant.sendToNext(context, Routes.motorcycleInfoRoute);
  }

  @override
  Widget build(BuildContext context) {
    const gap = YMargin(16);

    return BoldScaffold(
      title: 'Rider specifications',
      bottom: AppButton(text: 'Continue', onTap: _submit),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YMargin(4),
            const StepProgressHeader(
              step: 1,
              total: 3,
              label: 'Personal information',
            ),
            const YMargin(22),
            const ScreenHeader(
              title: 'Tell us about yourself',
              subtitle: "We've prefilled the details from your rider account.",
            ),
            const YMargin(22),
            CustomTextFieldWidget(
              controller: _name,
              labelText: 'Full name',
              textCapitalization: TextCapitalization.words,
              validator: AppValidators.fullName,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _phone,
              labelText: 'Phone number',
              keyboardType: TextInputType.phone,
              validator: AppValidators.phone,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _email,
              labelText: 'Email address',
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
            ),
            gap,
            CustomTextFieldWidget(
              controller: _address,
              labelText: 'Residential address',
              hintText: 'Enter your home address',
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => AppValidators.required(v, 'Address'),
            ),
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextFieldWidget(
                    controller: _city,
                    labelText: 'City',
                    hintText: 'Osogbo',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => AppValidators.required(v, 'City'),
                  ),
                ),
                const XMargin(12),
                Expanded(
                  child: AppDropdownField<String>(
                    labelText: 'State',
                    hintText: 'Select',
                    value: _state,
                    items: FormOptions.nigerianStates,
                    onChanged: (v) => setState(() => _state = v),
                    validator: (v) => v == null ? 'State is required' : null,
                  ),
                ),
              ],
            ),
            const YMargin(24),
          ],
        ),
      ),
    );
  }
}
