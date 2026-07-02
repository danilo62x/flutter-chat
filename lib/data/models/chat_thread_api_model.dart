import 'package:chat/domain/models/chat_thread.dart';

/// Raw API model for a message with manual JSON (de)serialization.
class MessageApiModel {
  const MessageApiModel({
    required this.id,
    required this.body,
    required this.fromMe,
    required this.time,
    this.status = 'read',
    this.kind = 'text',
    this.day = 'Hoje',
    this.attachmentLabel = '',
    this.attachmentMeta = '',
  });

  final String id;
  final String body;
  final bool fromMe;
  final String time;
  final String status;
  final String kind;
  final String day;
  final String attachmentLabel;
  final String attachmentMeta;

  factory MessageApiModel.fromJson(Map<String, dynamic> json) => MessageApiModel(
        id: (json['id'] ?? '') as String,
        body: (json['body'] ?? json['text'] ?? '') as String,
        fromMe: (json['from_me'] ?? false) as bool,
        time: (json['time'] ?? '') as String,
        status: (json['status'] ?? 'read') as String,
        kind: (json['kind'] ?? 'text') as String,
        day: (json['day'] ?? 'Hoje') as String,
        attachmentLabel: (json['attachment_label'] ?? '') as String,
        attachmentMeta: (json['attachment_meta'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'body': body,
        'from_me': fromMe,
        'time': time,
        'status': status,
        'kind': kind,
        'day': day,
        'attachment_label': attachmentLabel,
        'attachment_meta': attachmentMeta,
      };

  Message toDomain() => Message(
        id: id,
        text: body,
        fromMe: fromMe,
        time: time,
        status: MessageStatus.values.firstWhere(
          (s) => s.name == status,
          orElse: () => MessageStatus.read,
        ),
        kind: MessageKind.values.firstWhere(
          (k) => k.name == kind,
          orElse: () => MessageKind.text,
        ),
        day: day,
        attachmentLabel: attachmentLabel,
        attachmentMeta: attachmentMeta,
      );
}

/// Raw API model for a conversation thread with manual JSON (de)serialization.
class ChatThreadApiModel {
  const ChatThreadApiModel({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.online,
    this.muted = false,
    this.pinned = false,
    this.messages = const <MessageApiModel>[],
  });

  final String id;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final bool online;
  final bool muted;
  final bool pinned;
  final List<MessageApiModel> messages;

  factory ChatThreadApiModel.fromJson(Map<String, dynamic> json) {
    final rawMessages = (json['messages'] ?? const <dynamic>[]) as List<dynamic>;
    return ChatThreadApiModel(
      id: (json['id'] ?? '') as String,
      name: (json['name'] ?? json['title'] ?? '') as String,
      lastMessage: (json['last_message'] ?? json['preview'] ?? '') as String,
      time: (json['time'] ?? '') as String,
      unread: (json['unread'] ?? 0) as int,
      online: (json['online'] ?? false) as bool,
      muted: (json['muted'] ?? false) as bool,
      pinned: (json['pinned'] ?? false) as bool,
      messages: rawMessages
          .map((e) => MessageApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'last_message': lastMessage,
        'time': time,
        'unread': unread,
        'online': online,
        'muted': muted,
        'pinned': pinned,
        'messages': messages.map((e) => e.toJson()).toList(),
      };

  /// Transform the transport model into the clean domain model.
  ChatThread toDomain() => ChatThread(
        id: id,
        name: name,
        lastMessage: lastMessage,
        time: time,
        unreadCount: unread,
        isOnline: online,
        isMuted: muted,
        isPinned: pinned,
        messages: messages.map((e) => e.toDomain()).toList(),
      );
}
