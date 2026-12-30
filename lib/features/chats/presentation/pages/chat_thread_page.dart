import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/moviq_icon_button.dart';
import '../models/chat_models.dart';

/// Clean, minimal conversation thread with local demo replies.
class ChatThreadPage extends StatefulWidget {
  const ChatThreadPage({super.key, required this.conversation});

  final ChatConversation conversation;

  @override
  State<ChatThreadPage> createState() => _ChatThreadPageState();
}

class _ChatThreadPageState extends State<ChatThreadPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final List<ChatMessage> _messages = [...widget.conversation.messages];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isMe: true, time: 'Now'));
      _controller.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final conversation = widget.conversation;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        leadingWidth: context.w(68),
        titleSpacing: 0,
        leading: Padding(
          padding: EdgeInsets.only(left: context.w(16)),
          child: Center(
            child: MoviqIconButton(
              icon: AppIcons.arrowBack,
              tooltip: 'Back',
              size: context.w(42),
              onTap: () {
                if (context.canPop()) context.pop();
              },
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              width: context.w(34),
              height: context.h(34),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: conversation.color.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Text(
                conversation.initials,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(11),
                  fontWeight: AppFontWeights.bold,
                  color: conversation.color,
                ),
              ),
            ),
            SizedBox(width: context.w(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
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
                  Text(
                    'Typically replies in minutes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(
                      context.w(20),
                      context.h(12),
                      context.w(20),
                      context.h(12),
                    ),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) =>
                        _MessageBubble(message: _messages[index]),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.w(16),
                    context.h(8),
                    context.w(16),
                    context.h(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(14.5),
                            fontWeight: AppFontWeights.medium,
                            color: c.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type a message',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: context.w(16),
                              vertical: context.h(14),
                            ),
                            border: _border(c.outline),
                            enabledBorder: _border(c.outline),
                            focusedBorder: _border(c.brand, width: 1.6),
                            filled: true,
                            fillColor: c.surface,
                          ),
                        ),
                      ),
                      SizedBox(width: context.w(10)),
                      Semantics(
                        button: true,
                        label: 'Send message',
                        child: Material(
                          color: c.brand,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: _send,
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: context.w(50),
                              height: context.h(50),
                              child: Icon(
                                AppIcons.arrowUpward,
                                size: context.sp(22),
                                color: c.onBrand,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.sp(18)),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final isMe = message.isMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: context.h(12)),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.76,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: context.w(14),
                vertical: context.h(11),
              ),
              decoration: BoxDecoration(
                color: isMe ? c.brand : c.surfaceElevated,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(context.sp(18)),
                  topRight: Radius.circular(context.sp(18)),
                  bottomLeft: Radius.circular(isMe ? context.sp(18) : 5),
                  bottomRight: Radius.circular(isMe ? 5 : context.sp(18)),
                ),
                border: isMe ? null : Border.all(color: c.outline),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(13.5),
                  fontWeight: AppFontWeights.medium,
                  height: 1.4,
                  color: isMe ? c.onBrand : c.textPrimary,
                ),
              ),
            ),
            SizedBox(height: context.h(4)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(4)),
              child: Text(
                message.time,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(10),
                  fontWeight: AppFontWeights.medium,
                  color: c.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
