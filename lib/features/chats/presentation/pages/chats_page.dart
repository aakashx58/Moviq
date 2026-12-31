import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_animations.dart';
import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../models/chat_models.dart';
import 'chat_thread_page.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  Future<void> _refresh() async {
    await Future.delayed(AppAnimations.durationNormal);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: c.brand,
            displacement: 40,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                context.w(20),
                context.h(12),
                context.w(20),
                context.h(24),
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Chats', style: Theme.of(context).textTheme.headlineMedium),
                          SizedBox(height: context.h(6)),
                          Text(
                            'Talk to riders, support and your warehouse.',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: context.sp(13),
                              fontWeight: AppFontWeights.medium,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: context.w(12)),
                    Semantics(
                      button: true,
                      label: 'Notifications',
                      child: Material(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(context.sp(14)),
                        child: InkWell(
                          onTap: () => context.push(Routes.notifications),
                          borderRadius: BorderRadius.circular(context.sp(14)),
                          child: Container(
                            width: context.w(44),
                            height: context.h(44),
                            alignment: Alignment.center,
                            child: Icon(
                              AppIcons.notificationsNone,
                              size: context.sp(22),
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.h(16)),
                for (var i = 0; i < demoConversations.length; i++) ...[
                  _ConversationTile(
                    conversation: demoConversations[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatThreadPage(conversation: demoConversations[i]),
                      ),
                    ),
                  ),
                  if (i != demoConversations.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.onTap});

  final ChatConversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(22)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.sp(22)),
        child: Container(
          padding: EdgeInsets.all(context.sp(14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(22)),
            border: Border.all(color: c.outline),
          ),
          child: Row(
            children: [
              Container(
                width: context.w(48),
                height: context.h(48),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: conversation.color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  conversation.initials,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(14),
                    fontWeight: AppFontWeights.bold,
                    color: conversation.color,
                  ),
                ),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(14),
                        fontWeight: AppFontWeights.semiBold,
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.h(4)),
                    Text(
                      conversation.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(12.5),
                        fontWeight: AppFontWeights.medium,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.w(10)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    conversation.time,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(10.5),
                      fontWeight: AppFontWeights.medium,
                      color: c.textMuted,
                    ),
                  ),
                  SizedBox(height: context.h(6)),
                  if (conversation.unread > 0)
                    Container(
                      constraints: BoxConstraints(minWidth: context.w(20)),
                      height: context.h(20),
                      padding: EdgeInsets.symmetric(horizontal: context.w(6)),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.brand,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '${conversation.unread}',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: context.sp(10.5),
                          fontWeight: AppFontWeights.bold,
                          color: c.onBrand,
                        ),
                      ),
                    )
                  else
                    SizedBox(height: context.h(20)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
