import 'package:boldtron_driver/_lib.dart';

/// Step 2 – "Tell us about your motorcycle".
class MotorcycleInfoScreen extends ConsumerStatefulWidget {
  const MotorcycleInfoScreen({super.key});

  @override
  ConsumerState<MotorcycleInfoScreen> createState() =>
      _MotorcycleInfoScreenState();
}

class _MotorcycleInfoScreenState extends ConsumerState<MotorcycleInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final MotorcycleInfo _bike = ref.read(authControllerProvider).motorcycle;
  late final _make = TextEditingController(text: _bike.make);
  late final _model = TextEditingController(text: _bike.model);
  late final _plate = TextEditingController(text: _bike.plateNumber);
  late final _color = TextEditingController(text: _bike.color);
  late int? _year = _bike.year;

  @override
  void dispose() {
    for (final c in [_make, _model, _plate, _color]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(authControllerProvider)
        .saveMotorcycle(
          MotorcycleInfo(
            make: _make.text.trim(),
            model: _model.text.trim(),
            plateNumber: _plate.text.trim().toUpperCase(),
            color: _color.text.trim(),
            year: _year,
          ),
        );
    Constant.sendToNext(context, Routes.verifyDocumentsRoute);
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
              step: 2,
              total: 3,
              label: 'Motorcycle information',
            ),
            const YMargin(22),
            const ScreenHeader(
              title: 'Tell us about your motorcycle',
              subtitle: "Add the motorcycle you'll use for Boldtron deliveries.",
            ),
            const YMargin(22),
            CustomTextFieldWidget(
              controller: _make,
              labelText: 'Motorcycle make',
              hintText: 'Honda',
              textCapitalization: TextCapitalization.words,
              validator: (v) => AppValidators.required(v, 'Make'),
            ),
            gap,
            CustomTextFieldWidget(
              controller: _model,
              labelText: 'Model',
              hintText: 'Ace 125',
              textCapitalization: TextCapitalization.words,
              validator: (v) => AppValidators.required(v, 'Model'),
            ),
            gap,
            CustomTextFieldWidget(
              controller: _plate,
              labelText: 'Plate Number',
              hintText: 'LAG 487 QK',
              textCapitalization: TextCapitalization.characters,
              validator: (v) => AppValidators.required(v, 'Plate number'),
            ),
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextFieldWidget(
                    controller: _color,
                    labelText: 'Color',
                    hintText: 'Black',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => AppValidators.required(v, 'Color'),
                  ),
                ),
                const XMargin(12),
                Expanded(
                  child: AppDropdownField<int>(
                    labelText: 'Year',
                    hintText: 'Select',
                    value: _year,
                    items: FormOptions.motorcycleYears,
                    onChanged: (v) => setState(() => _year = v),
                    validator: (v) => v == null ? 'Year is required' : null,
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
