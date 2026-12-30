import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/moviq_app_bar.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/shipment.dart';
import '../cubit/shipment_cubit.dart';
import '../cubit/shipment_state.dart';
import '../widgets/shipment_visuals.dart';
import '../widgets/tracking_timeline.dart';

class ShipmentDetailPage extends StatelessWidget {
  const ShipmentDetailPage({super.key, required this.shipmentId});

  final String shipmentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MoviqAppBar(title: 'Shipment details'),
      body: BlocBuilder<ShipmentCubit, ShipmentState>(
        builder: (context, state) {
          Shipment? shipment;
          for (final item in state.shipments) {
            if (item.id == shipmentId) {
              shipment = item;
              break;
            }
          }

          if (shipment == null) {
            return EmptyState(
              icon: AppIcons.searchOff,
              title: 'Shipment not found',
              message: 'This shipment may have been removed or is no longer available.',
              action: BrandButton(
                label: 'Back to orders',
                expanded: false,
                height: context.h(48),
                onPressed: () {
                  if (Navigator.of(context).canPop()) Navigator.of(context).pop();
                },
              ),
            );
          }

          return _DetailView(
            shipment: shipment,
            isSubmitting: state.isSubmitting,
          );
        },
      ),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.shipment, required this.isSubmitting});

  final Shipment shipment;
  final bool isSubmitting;

  Future<void> _cancelShipment(BuildContext context) async {
    final cubit = context.read<ShipmentCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final c = dialogContext.moviq;
        return AlertDialog(
          backgroundColor: c.surfaceElevated,
          surfaceTintColor: AppColors.commonTransparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.sp(24)),
          ),
          titlePadding: EdgeInsets.fromLTRB(
            context.w(22),
            context.h(22),
            context.w(22),
            0,
          ),
          contentPadding: EdgeInsets.fromLTRB(
            context.w(22),
            context.h(10),
            context.w(22),
            context.h(20),
          ),
          title: Text(
            'Cancel this shipment?',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(18),
              fontWeight: AppFontWeights.bold,
              letterSpacing: -0.3,
              color: c.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'This stops the delivery and notifies the courier. You cannot undo this action.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(13.5),
                  fontWeight: AppFontWeights.medium,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              SizedBox(height: context.h(22)),
              Row(
                children: [
                  Expanded(
                    child: BrandButton(
                      label: 'Keep it',
                      variant: BrandButtonVariant.surface,
                      height: context.h(48),
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  SizedBox(width: context.w(10)),
                  Expanded(
                    child: BrandButton(
                      label: 'Cancel shipment',
                      variant: BrandButtonVariant.danger,
                      height: context.h(48),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (confirmed != true) return;

    final ok = await cubit.cancelShipment(shipment.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Shipment ${shipment.trackingNumber} cancelled.'
              : cubit.state.errorMessage ??
                    'Could not cancel the shipment. Please try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final accent = serviceColor(shipment.serviceType);
    final statusTint = statusColor(shipment.status);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        context.w(20),
        context.h(4),
        context.w(20),
        context.h(32),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary -------------------------------------------------------
              Container(
                padding: EdgeInsets.all(context.sp(18)),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(context.sp(26)),
                  border: Border.all(color: c.outline),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: context.w(48),
                          height: context.h(48),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(context.sp(15)),
                          ),
                          child: Icon(
                            serviceIcon(shipment.serviceType),
                            size: context.sp(23),
                            color: accent,
                          ),
                        ),
                        SizedBox(width: context.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shipment.trackingNumber,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: context.sp(16),
                                  fontWeight: AppFontWeights.bold,
                                  letterSpacing: 0.1,
                                  color: c.textPrimary,
                                ),
                              ),
                              SizedBox(height: context.h(3)),
                              Text(
                                '${shipment.serviceType.label} · ${Formatters.date(shipment.createdAt)}',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: context.sp(12),
                                  fontWeight: AppFontWeights.medium,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          Formatters.currency(shipment.price),
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(17),
                            fontWeight: AppFontWeights.bold,
                            letterSpacing: -0.3,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.h(16)),
                    Row(
                      children: [
                        StatusBadge(
                          label: shipment.status.label,
                          color: statusTint,
                        ),
                        const Spacer(),
                        Text(
                          'Updated ${Formatters.relative(shipment.timeline.isEmpty ? shipment.createdAt : shipment.timeline.last.time)}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(11.5),
                            fontWeight: AppFontWeights.medium,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.h(16)),

              // Route ---------------------------------------------------------
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(context.sp(18)),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(context.sp(26)),
                  border: Border.all(color: c.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _MicroLabel(text: 'Route'),
                    SizedBox(height: context.h(16)),
                    _RoutePoint(
                      label: 'Pickup',
                      location: shipment.origin,
                      dotColor: c.brand,
                      isOrigin: true,
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: context.w(6.5)),
                      child: Container(
                        width: context.w(2),
                        height: context.h(26),
                        margin: EdgeInsets.symmetric(vertical: context.h(4)),
                        decoration: BoxDecoration(
                          color: c.outline,
                          borderRadius: BorderRadius.circular(context.sp(2)),
                        ),
                      ),
                    ),
                    _RoutePoint(
                      label: 'Drop-off',
                      location: shipment.destination,
                      subtitle:
                          '${shipment.recipientName} · ${shipment.recipientPhone}',
                      dotColor: AppColors.green,
                    ),
                    if (shipment.currentLocation.isNotEmpty &&
                        shipment.isActive) ...[
                      SizedBox(height: context.h(16)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.w(12),
                          vertical: context.h(11),
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceElevated,
                          borderRadius: BorderRadius.circular(context.sp(14)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.nearMe,
                              size: context.sp(15),
                              color: c.brand,
                            ),
                            SizedBox(width: context.w(8)),
                            Expanded(
                              child: Text(
                                'Last seen · ${shipment.currentLocation}',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: context.sp(12),
                                  fontWeight: AppFontWeights.medium,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: context.h(16)),

              // Details -------------------------------------------------------
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: 'Recipient',
                        value: shipment.recipientName,
                        icon: AppIcons.person,
                      ),
                    ),
                    SizedBox(width: context.w(12)),
                    Expanded(
                      child: _InfoTile(
                        label: 'Phone',
                        value: shipment.recipientPhone,
                        icon: AppIcons.call,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.h(12)),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: 'Weight',
                        value:
                            '${shipment.weightKg == shipment.weightKg.roundToDouble() ? shipment.weightKg.toInt() : shipment.weightKg} kg',
                        icon: AppIcons.scale,
                      ),
                    ),
                    SizedBox(width: context.w(12)),
                    Expanded(
                      child: _InfoTile(
                        label: 'Est. delivery',
                        value: Formatters.date(shipment.estimatedDelivery),
                        icon: AppIcons.event,
                      ),
                    ),
                  ],
                ),
              ),
              if (shipment.notes.trim().isNotEmpty) ...[
                SizedBox(height: context.h(16)),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(context.sp(16)),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(context.sp(22)),
                    border: Border.all(color: c.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _MicroLabel(text: 'Note'),
                      SizedBox(height: context.h(8)),
                      Text(
                        shipment.notes,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: context.sp(13),
                          fontWeight: AppFontWeights.medium,
                          height: 1.5,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: context.h(24)),

              // Timeline ------------------------------------------------------
              const SectionHeader(title: 'Tracking history'),
              SizedBox(height: context.h(16)),
              TrackingTimeline(events: shipment.timeline),
              SizedBox(height: context.h(24)),

              if (shipment.isActive)
                BrandButton(
                  label: 'Cancel shipment',
                  variant: BrandButtonVariant.danger,
                  icon: AppIcons.close,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting
                      ? null
                      : () => _cancelShipment(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MicroLabel extends StatelessWidget {
  const _MicroLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: context.sp(10.5),
        fontWeight: AppFontWeights.semiBold,
        letterSpacing: 1.1,
        color: c.textMuted,
      ),
    );
  }
}

class _RoutePoint extends StatelessWidget {
  const _RoutePoint({
    required this.label,
    required this.location,
    required this.dotColor,
    this.subtitle,
    this.isOrigin = false,
  });

  final String label;
  final String location;
  final Color dotColor;
  final String? subtitle;
  final bool isOrigin;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: context.h(4)),
          child: Container(
            width: context.sp(15),
            height: context.sp(15),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOrigin ? AppColors.commonTransparent : dotColor,
              border: Border.all(color: dotColor, width: 2.5),
            ),
          ),
        ),
        SizedBox(width: context.w(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(10),
                  fontWeight: AppFontWeights.semiBold,
                  letterSpacing: 1.0,
                  color: c.textMuted,
                ),
              ),
              SizedBox(height: context.h(3)),
              Text(
                location,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(15),
                  fontWeight: AppFontWeights.semiBold,
                  color: c.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: context.h(3)),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(12.5),
                    fontWeight: AppFontWeights.medium,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Container(
      padding: EdgeInsets.all(context.sp(14)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(context.sp(20)),
        border: Border.all(color: c.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: context.sp(14), color: c.textMuted),
              SizedBox(width: context.w(6)),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(10),
                    fontWeight: AppFontWeights.semiBold,
                    letterSpacing: 0.9,
                    color: c.textMuted,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(10)),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(13.5),
              fontWeight: AppFontWeights.semiBold,
              height: 1.3,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
