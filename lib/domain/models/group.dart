/// A group conversation shown in the Groups tab (clean domain model).
class Group {
  const Group({
    required this.id,
    required this.name,
    required this.members,
    required this.lastSender,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.memberCount = 0,
  });

  final String id;
  final String name;

  /// Sample member names used to draw the stacked avatar cluster.
  final List<String> members;

  /// Display name of whoever sent the last message.
  final String lastSender;
  final String lastMessage;
  final String time;
  final int unreadCount;

  /// Total members; falls back to [members] length when not provided.
  final int memberCount;

  int get totalMembers => memberCount == 0 ? members.length : memberCount;
  bool get hasUnread => unreadCount > 0;
}
