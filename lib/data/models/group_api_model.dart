import 'package:chat/domain/models/group.dart';

/// Raw API model for a group conversation with manual JSON (de)serialization.
class GroupApiModel {
  const GroupApiModel({
    required this.id,
    required this.name,
    required this.members,
    required this.lastSender,
    required this.lastMessage,
    required this.time,
    this.unread = 0,
    this.memberCount = 0,
  });

  final String id;
  final String name;
  final List<String> members;
  final String lastSender;
  final String lastMessage;
  final String time;
  final int unread;
  final int memberCount;

  factory GroupApiModel.fromJson(Map<String, dynamic> json) {
    final rawMembers = (json['members'] ?? const <dynamic>[]) as List<dynamic>;
    return GroupApiModel(
      id: (json['id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      members: rawMembers.map((e) => e as String).toList(),
      lastSender: (json['last_sender'] ?? '') as String,
      lastMessage: (json['last_message'] ?? '') as String,
      time: (json['time'] ?? '') as String,
      unread: (json['unread'] ?? 0) as int,
      memberCount: (json['member_count'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'members': members,
        'last_sender': lastSender,
        'last_message': lastMessage,
        'time': time,
        'unread': unread,
        'member_count': memberCount,
      };

  Group toDomain() => Group(
        id: id,
        name: name,
        members: members,
        lastSender: lastSender,
        lastMessage: lastMessage,
        time: time,
        unreadCount: unread,
        memberCount: memberCount,
      );
}
