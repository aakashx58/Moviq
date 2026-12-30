import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/shipment.dart';
import 'shipment_visuals.dart';

/// Clean list card for a shipment.
class ShipmentCard extends StatelessWidget {
  const ShipmentCard({super.key, required this.shipment, this.onTap});

  final Shipment shipment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final accent = serviceColor(shipment.serviceType);

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(22)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.sp(22)),
        child: Container(
          padding: EdgeInsets.all(context.sp(16)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(22)),
            border: Border.all(color: c.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: context.w(40),
                    height: context.h(40),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(context.sp(13)),
                    ),
                    child: Icon(
                      serviceIcon(shipment.serviceType),
                      size: context.sp(20),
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
                            fontSize: context.sp(14),
                            fontWeight: AppFontWeights.bold,
                            letterSpacing: 0.1,
                            color: c.textPrimary,
                          ),
                        ),
                        SizedBox(height: context.h(3)),
                        Text(
                          '${shipment.serviceType.label} · ${Formatters.relative(shipment.createdAt)}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(11.5),
                            fontWeight: AppFontWeights.medium,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: context.w(8)),
                  StatusBadge(
                    label: shipment.status.label,
                    color: statusColor(shipment.status),
                  ),
                ],
              ),
              SizedBox(height: context.h(14)),
              Row(
                children: [
                  Icon(
                    AppIcons.route,
                    size: context.sp(16),
                    color: c.textMuted,
                  ),
                  SizedBox(width: context.w(8)),
                  Expanded(
                    child: Text(
                      '${shipment.origin}  →  ${shipment.destination}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(12.5),
                        fontWeight: AppFontWeights.medium,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.h(12)),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'For ${shipment.recipientName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(12),
                        fontWeight: AppFontWeights.medium,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                  Text(
                    Formatters.currency(shipment.price),
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(14.5),
                      fontWeight: AppFontWeights.bold,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
