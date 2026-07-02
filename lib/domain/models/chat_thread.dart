/// Delivery state of an outgoing message, rendered as check marks in the bubble.
enum MessageStatus { sent, delivered, read }

/// The kind of content a message carries (drives the bubble layout).
enum MessageKind { text, image, voice, file }

/// A single message inside a conversation (clean domain model).
class Message {
  const Message({
    required this.id,
    required this.text,
    required this.fromMe,
    required this.time,
    this.status = MessageStatus.read,
    this.kind = MessageKind.text,
    this.day = 'Hoje',
    this.attachmentLabel = '',
    this.attachmentMeta = '',
  });

  final String id;
  final String text;

  /// `true` when the message was sent by the current user (outgoing bubble).
  final bool fromMe;

  /// Short display time, e.g. `09:42`.
  final String time;

  /// Read-receipt state (only meaningful for outgoing messages).
  final MessageStatus status;

  /// Content type; anything other than [MessageKind.text] renders an attachment.
  final MessageKind kind;

  /// Day bucket used to draw date separators, e.g. `Hoje`, `Ontem`.
  final String day;

  /// Title of an attachment (file name, caption or voice length).
  final String attachmentLabel;

  /// Secondary attachment detail (file size, media count, etc.).
  final String attachmentMeta;

  bool get isAttachment => kind != MessageKind.text;
}

/// A conversation thread shown in the chat list (clean domain model).
class ChatThread {
  const ChatThread({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isMuted = false,
    this.isPinned = false,
    this.lastStatus,
    this.messages = const <Message>[],
  });

  final String id;
  final String name;
  final String lastMessage;

  /// Short display time of the last message, e.g. `09:42`.
  final String time;
  final int unreadCount;
  final bool isOnline;
  final bool isMuted;
  final bool isPinned;

  /// Delivery state of the last message when it was sent by the current user.
  final MessageStatus? lastStatus;
  final List<Message> messages;

  bool get hasUnread => unreadCount > 0;
}
