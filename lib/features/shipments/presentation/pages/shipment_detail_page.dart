import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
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
              icon: Icons.search_off_rounded,
              title: 'Shipment not found',
              message: 'This shipment may have been removed or is no longer available.',
              action: BrandButton(
                label: 'Back to orders',
                expanded: false,
                height: 48,
                onPressed: () => Navigator.of(context).maybePop(),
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
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
          contentPadding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
          title: Text(
            'Cancel this shipment?',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w700,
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
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: BrandButton(
                      label: 'Keep it',
                      variant: BrandButtonVariant.surface,
                      height: 48,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BrandButton(
                      label: 'Cancel shipment',
                      variant: BrandButtonVariant.danger,
                      height: 48,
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
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary -------------------------------------------------------
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: c.outline),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            serviceIcon(shipment.serviceType),
                            size: 23,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shipment.trackingNumber,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.1,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${shipment.serviceType.label} · ${Formatters.date(shipment.createdAt)}',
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
                        Text(
                          Formatters.currency(shipment.price),
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Route ---------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: c.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MicroLabel(text: 'Route'),
                    const SizedBox(height: 16),
                    _RoutePoint(
                      label: 'Pickup',
                      location: shipment.origin,
                      dotColor: c.brand,
                      isOrigin: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 6.5),
                      child: Container(
                        width: 2,
                        height: 26,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: c.outline,
                          borderRadius: BorderRadius.circular(2),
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
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.near_me_rounded,
                              size: 15,
                              color: c.brand,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Last seen · ${shipment.currentLocation}',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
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
              const SizedBox(height: 16),

              // Details -------------------------------------------------------
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: 'Recipient',
                        value: shipment.recipientName,
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoTile(
                        label: 'Phone',
                        value: shipment.recipientPhone,
                        icon: Icons.call_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: 'Weight',
                        value:
                            '${shipment.weightKg == shipment.weightKg.roundToDouble() ? shipment.weightKg.toInt() : shipment.weightKg} kg',
                        icon: Icons.scale_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoTile(
                        label: 'Est. delivery',
                        value: Formatters.date(shipment.estimatedDelivery),
                        icon: Icons.event_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              if (shipment.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: c.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MicroLabel(text: 'Note'),
                      const SizedBox(height: 8),
                      Text(
                        shipment.notes,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Timeline ------------------------------------------------------
              const SectionHeader(title: 'Tracking history'),
              const SizedBox(height: 16),
              TrackingTimeline(events: shipment.timeline),
              const SizedBox(height: 24),

              if (shipment.isActive)
                BrandButton(
                  label: 'Cancel shipment',
                  variant: BrandButtonVariant.danger,
                  icon: Icons.close_rounded,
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
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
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
          padding: const EdgeInsets.only(top: 4),
          child: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOrigin ? Colors.transparent : dotColor,
              border: Border.all(color: dotColor, width: 2.5),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                location,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: c.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.9,
                    color: c.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
