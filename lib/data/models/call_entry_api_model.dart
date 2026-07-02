import 'package:chat/domain/models/call_entry.dart';

/// Raw API model for a call-history entry with manual JSON (de)serialization.
class CallEntryApiModel {
  const CallEntryApiModel({
    required this.id,
    required this.name,
    required this.direction,
    required this.time,
    this.video = false,
    this.count = 1,
  });

  final String id;
  final String name;
  final String direction;
  final String time;
  final bool video;
  final int count;

  factory CallEntryApiModel.fromJson(Map<String, dynamic> json) =>
      CallEntryApiModel(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        direction: (json['direction'] ?? 'incoming') as String,
        time: (json['time'] ?? '') as String,
        video: (json['video'] ?? false) as bool,
        count: (json['count'] ?? 1) as int,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'direction': direction,
        'time': time,
        'video': video,
        'count': count,
      };

  CallEntry toDomain() => CallEntry(
        id: id,
        name: name,
        direction: CallDirection.values.firstWhere(
          (d) => d.name == direction,
          orElse: () => CallDirection.incoming,
        ),
        time: time,
        isVideo: video,
        count: count,
      );
}
