import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// One chat message in a conversation thread.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isMe,
    required this.time,
  });

  final String text;
  final bool isMe;
  final String time;
}

/// A conversation shown on the Chats tab.
class ChatConversation {
  const ChatConversation({
    required this.name,
    required this.initials,
    required this.preview,
    required this.time,
    required this.color,
    required this.messages,
    this.unread = 0,
  });

  final String name;
  final String initials;
  final String preview;
  final String time;
  final Color color;
  final int unread;
  final List<ChatMessage> messages;
}

/// Demo conversations so the Chats tab is useful without a backend.
const List<ChatConversation> demoConversations = [
  ChatConversation(
    name: 'Moviq Support',
    initials: 'MS',
    preview: 'Your parcel MVQ-3T9X2B is out for delivery.',
    time: '2m',
    color: AppColors.brand,
    unread: 2,
    messages: [
      ChatMessage(
        text: 'Hi there 👋 How can we help you move today?',
        isMe: false,
        time: '09:12',
      ),
      ChatMessage(
        text: 'Where is my Lekki delivery right now?',
        isMe: true,
        time: '09:14',
      ),
      ChatMessage(
        text:
            'Your parcel MVQ-3T9X2B is out for delivery and should arrive within 2 hours.',
        isMe: false,
        time: '09:15',
      ),
      ChatMessage(text: 'Perfect, thank you!', isMe: true, time: '09:16'),
    ],
  ),
  ChatConversation(
    name: 'Musa · Dispatch rider',
    initials: 'MD',
    preview: 'I am at the pickup point now.',
    time: '18m',
    color: AppColors.green,
    unread: 1,
    messages: [
      ChatMessage(
        text: 'Good morning! I am heading to Victoria Island for the pickup.',
        isMe: false,
        time: '08:42',
      ),
      ChatMessage(
        text: 'Great — the package is with the front desk.',
        isMe: true,
        time: '08:45',
      ),
      ChatMessage(
        text: 'I am at the pickup point now.',
        isMe: false,
        time: '08:58',
      ),
    ],
  ),
  ChatConversation(
    name: 'Moviq Warehouse',
    initials: 'MW',
    preview: 'Pickup confirmed for 2:30 PM.',
    time: '1h',
    color: AppColors.teal,
    messages: [
      ChatMessage(
        text: 'Pickup confirmed for 2:30 PM at Ikeja Hub.',
        isMe: false,
        time: '07:30',
      ),
      ChatMessage(text: 'Noted, thanks!', isMe: true, time: '07:36'),
    ],
  ),
  ChatConversation(
    name: 'Amaka Nwosu',
    initials: 'AN',
    preview: 'Received it — thank you!',
    time: 'Yesterday',
    color: AppColors.purple,
    messages: [
      ChatMessage(
        text: 'Hi, is the delivery still coming today?',
        isMe: false,
        time: '17:02',
      ),
      ChatMessage(
        text: 'Yes, the rider is on the way to Lekki Phase 1.',
        isMe: true,
        time: '17:05',
      ),
      ChatMessage(text: 'Received it — thank you!', isMe: false, time: '18:20'),
    ],
  ),
];
