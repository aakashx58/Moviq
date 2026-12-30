import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../domain/entities/shipment.dart';

/// Vertical journey timeline for a shipment.
class TrackingTimeline extends StatelessWidget {
  const TrackingTimeline({super.key, required this.events});

  final List<ShipmentEvent> events;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          _TimelineRow(
            event: events[i],
            isLast: i == events.length - 1,
            nextDone: i + 1 < events.length ? events[i + 1].done : false,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.isLast,
    required this.nextDone,
  });

  final ShipmentEvent event;
  final bool isLast;
  final bool nextDone;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: context.w(22),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: context.h(2)),
                  child: Container(
                    width: context.sp(16),
                    height: context.sp(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: event.done ? c.brand : AppColors.commonTransparent,
                      border: Border.all(
                        color: event.done ? c.brand : c.outline,
                        width: 2,
                      ),
                    ),
                    child: event.done
                        ? Center(
                            child: Container(
                              width: context.sp(6),
                              height: context.sp(6),
                              decoration: BoxDecoration(
                                color: c.onBrand,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: context.w(2),
                      margin: EdgeInsets.symmetric(vertical: context.h(5)),
                      decoration: BoxDecoration(
                        color: event.done && nextDone
                            ? c.brand.withValues(alpha: 0.45)
                            : c.outline,
                        borderRadius: BorderRadius.circular(context.sp(2)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: context.w(12)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : context.h(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(13.5),
                      fontWeight: AppFontWeights.semiBold,
                      color: event.done ? c.textPrimary : c.textMuted,
                    ),
                  ),
                  SizedBox(height: context.h(3)),
                  Text(
                    event.description,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(12),
                      fontWeight: AppFontWeights.medium,
                      height: 1.4,
                      color: event.done ? c.textSecondary : c.textMuted,
                    ),
                  ),
                  SizedBox(height: context.h(4)),
                  Text(
                    Formatters.dateTime(event.time),
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(10.5),
                      fontWeight: AppFontWeights.medium,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
