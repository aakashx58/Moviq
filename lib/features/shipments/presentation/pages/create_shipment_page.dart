import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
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

  double get _estimate => ShipmentPricing.estimate(_serviceType, _weight);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_submitting) return;

    setState(() => _submitting = true);

    final cubit = context.read<ShipmentCubit>();
    final messenger = ScaffoldMessenger.of(context);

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

    context.go('${Routes.shipmentDetail}/${created.id}');
    messenger.showSnackBar(
      SnackBar(content: Text('${created.trackingNumber} is on its way.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Scaffold(
      appBar: const MoviqAppBar(title: 'New shipment'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.w(20),
                  context.h(4),
                  context.w(20),
                  context.h(16),
                ),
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
                          SizedBox(height: context.h(6)),
                          Text(
                            'Pick a service, add the route and we will handle the rest.',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: context.sp(13.5),
                              fontWeight: AppFontWeights.medium,
                              height: 1.5,
                              color: c.textSecondary,
                            ),
                          ),
                          SizedBox(height: context.h(18)),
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
                          SizedBox(height: context.h(24)),
                          AppTextField(
                            controller: _originController,
                            label: 'Pickup location',
                            hint: 'e.g. Ikeja, Lagos',
                            prefixIcon: AppIcons.tripOrigin,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            validator: (value) => Validators.required(
                              value,
                              field: 'Pickup location',
                            ),
                          ),
                          SizedBox(height: context.h(16)),
                          AppTextField(
                            controller: _destinationController,
                            label: 'Drop-off location',
                            hint: 'e.g. Wuse II, Abuja',
                            prefixIcon: AppIcons.locationOnOutline,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            validator: (value) => Validators.required(
                              value,
                              field: 'Drop-off location',
                            ),
                          ),
                          SizedBox(height: context.h(16)),
                          AppTextField(
                            controller: _nameController,
                            label: 'Recipient name',
                            hint: 'Who receives this package?',
                            prefixIcon: AppIcons.person,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                Validators.required(value, field: 'Recipient name'),
                          ),
                          SizedBox(height: context.h(16)),
                          AppTextField(
                            controller: _phoneController,
                            label: 'Recipient phone',
                            hint: '+234 801 555 0100',
                            prefixIcon: AppIcons.phone,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            validator: Validators.phone,
                          ),
                          SizedBox(height: context.h(16)),
                          AppTextField(
                            controller: _weightController,
                            label: 'Package weight',
                            hint: '1',
                            prefixIcon: AppIcons.scale,
                            suffixText: 'kg',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            validator: Validators.weight,
                            onChanged: (_) => setState(() {}),
                          ),
                          SizedBox(height: context.h(16)),
                          AppTextField(
                            controller: _notesController,
                            label: 'Notes (optional)',
                            hint: 'Fragile, call on arrival…',
                            prefixIcon: AppIcons.notes,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _StickyBottomBar(
              estimate: _estimate,
              serviceType: _serviceType,
              weightKg: _weight,
              onConfirm: _submitting ? null : _submit,
              isLoading: _submitting,
            ),
          ],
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
          padding: EdgeInsets.symmetric(
            horizontal: context.w(14),
            vertical: context.h(10),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: active ? c.brand : c.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                serviceIcon(type),
                size: context.sp(16),
                color: active ? c.brand : accent,
              ),
              SizedBox(width: context.w(7)),
              Text(
                type.label,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(12.5),
                  fontWeight: AppFontWeights.semiBold,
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

class _StickyBottomBar extends StatelessWidget {
  const _StickyBottomBar({
    required this.estimate,
    required this.serviceType,
    required this.weightKg,
    required this.onConfirm,
    required this.isLoading,
  });

  final double estimate;
  final ServiceType serviceType;
  final double weightKg;
  final VoidCallback? onConfirm;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: EdgeInsets.fromLTRB(
        context.w(16),
        context.h(10),
        context.w(16),
        context.h(16) + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.outline, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.commonBlack.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left side: Compact estimate info
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ESTIMATED',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(9.5),
                      fontWeight: AppFontWeights.semiBold,
                      letterSpacing: 1.0,
                      color: c.textMuted,
                    ),
                  ),
                  SizedBox(height: context.h(2)),
                  Row(
                    children: [
                      Text(
                        Formatters.currency(estimate),
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: context.sp(20),
                          fontWeight: AppFontWeights.bold,
                          letterSpacing: -0.5,
                          color: c.textPrimary,
                        ),
                      ),
                      SizedBox(width: context.w(10)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.w(8),
                          vertical: context.h(3),
                        ),
                        decoration: BoxDecoration(
                          color: c.brandSoft,
                          borderRadius: BorderRadius.circular(context.sp(12)),
                        ),
                        child: Text(
                          weightKg <= 0 ? 'Add weight' : '${serviceType.label} · ${weightKg == weightKg.roundToDouble() ? weightKg.toInt() : weightKg} kg',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(10.5),
                            fontWeight: AppFontWeights.semiBold,
                            color: c.brand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: context.w(16)),
            // Right side: Confirm button
            SizedBox(
              width: context.w(130),
              child: BrandButton(
                label: 'Confirm',
                icon: AppIcons.check,
                isLoading: isLoading,
                onPressed: onConfirm,
                height: 48,
                expanded: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}