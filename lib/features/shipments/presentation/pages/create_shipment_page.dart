import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/moviq_app_bar.dart';
import '../../domain/entities/create_shipment_params.dart';
import '../../domain/entities/shipment.dart';
import '../../domain/shipment_pricing.dart';
import '../cubit/shipment_cubit.dart';
import '../models/create_shipment_args.dart';
import '../widgets/shipment_visuals.dart';

class CreateShipmentPage extends StatefulWidget {
  const CreateShipmentPage({super.key, this.args = const CreateShipmentArgs()});

  final CreateShipmentArgs args;

  @override
  State<CreateShipmentPage> createState() => _CreateShipmentPageState();
}

class _CreateShipmentPageState extends State<CreateShipmentPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _originController;
  late final TextEditingController _destinationController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _weightController = TextEditingController(text: '1');
  final _notesController = TextEditingController();
  late ServiceType _serviceType;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _serviceType = widget.args.serviceType;
    _originController = TextEditingController(text: widget.args.origin);
    _destinationController = TextEditingController(
      text: widget.args.destination,
    );
    _nameController = TextEditingController(text: widget.args.recipientName);
    _phoneController = TextEditingController(text: widget.args.recipientPhone);
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _weight => double.tryParse(_weightController.text.trim()) ?? 0;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_submitting) return;

    setState(() => _submitting = true);

    final cubit = context.read<ShipmentCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final created = await cubit.createShipment(
      CreateShipmentParams(
        serviceType: _serviceType,
        origin: _originController.text.trim(),
        destination: _destinationController.text.trim(),
        recipientName: _nameController.text.trim(),
        recipientPhone: _phoneController.text.trim(),
        weightKg: _weight,
        notes: _notesController.text.trim(),
      ),
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (created == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            cubit.state.errorMessage ??
                'Could not create the shipment. Please try again.',
          ),
        ),
      );
      return;
    }

    navigator.pushReplacementNamed(
      Routes.shipmentDetail,
      arguments: created.id,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text('${created.trackingNumber} is on its way.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final estimate = ShipmentPricing.estimate(_serviceType, _weight);

    return Scaffold(
      appBar: const MoviqAppBar(title: 'New shipment'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'What are we moving?',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pick a service, add the route and we will handle the rest.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final type in ServiceType.values)
                          _ServiceChip(
                            type: type,
                            active: _serviceType == type,
                            onTap: () => setState(() => _serviceType = type),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _originController,
                      label: 'Pickup location',
                      hint: 'e.g. Ikeja, Lagos',
                      prefixIcon: Icons.trip_origin_rounded,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          Validators.required(value, field: 'Pickup location'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _destinationController,
                      label: 'Drop-off location',
                      hint: 'e.g. Wuse II, Abuja',
                      prefixIcon: Icons.location_on_outlined,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) => Validators.required(
                        value,
                        field: 'Drop-off location',
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _nameController,
                      label: 'Recipient name',
                      hint: 'Who receives this package?',
                      prefixIcon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          Validators.required(value, field: 'Recipient name'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phoneController,
                      label: 'Recipient phone',
                      hint: '+234 801 555 0100',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _weightController,
                      label: 'Package weight',
                      hint: '1',
                      prefixIcon: Icons.scale_outlined,
                      suffixText: 'kg',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: Validators.weight,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _notesController,
                      label: 'Notes (optional)',
                      hint: 'Fragile, call on arrival…',
                      prefixIcon: Icons.notes_rounded,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 20),
                    _EstimateCard(
                      estimate: estimate,
                      serviceType: _serviceType,
                      weightKg: _weight,
                    ),
                    const SizedBox(height: 20),
                    BrandButton(
                      label: 'Confirm shipment',
                      icon: Icons.check_rounded,
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({
    required this.type,
    required this.active,
    required this.onTap,
  });

  final ServiceType type;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final accent = serviceColor(type);

    return Material(
      color: active ? c.brandSoft : c.surface,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: active ? c.brand : c.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                serviceIcon(type),
                size: 16,
                color: active ? c.brand : accent,
              ),
              const SizedBox(width: 7),
              Text(
                type.label,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active ? c.brand : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard({
    required this.estimate,
    required this.serviceType,
    required this.weightKg,
  });

  final double estimate;
  final ServiceType serviceType;
  final double weightKg;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final weightLabel = weightKg <= 0
        ? 'Add a package weight'
        : '${serviceType.label} · ${weightKg == weightKg.roundToDouble() ? weightKg.toInt() : weightKg} kg';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ESTIMATED COST',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: c.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(estimate),
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  weightLabel,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: c.brandSoft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 22,
              color: c.brand,
            ),
          ),
        ],
      ),
    );
  }
}
