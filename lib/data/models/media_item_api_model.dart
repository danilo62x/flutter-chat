import 'package:chat/domain/models/media_item.dart';

/// Raw API model for a shared media/document item (manual JSON mapping).
class MediaItemApiModel {
  const MediaItemApiModel({
    required this.id,
    required this.kind,
    required this.label,
    this.meta = '',
  });

  final String id;
  final String kind;
  final String label;
  final String meta;

  factory MediaItemApiModel.fromJson(Map<String, dynamic> json) =>
      MediaItemApiModel(
        id: (json['id'] ?? '') as String,
        kind: (json['kind'] ?? 'photo') as String,
        label: (json['label'] ?? '') as String,
        meta: (json['meta'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'kind': kind,
        'label': label,
        'meta': meta,
      };

  MediaItem toDomain() => MediaItem(
        id: id,
        kind: MediaKind.values.firstWhere(
          (k) => k.name == kind,
          orElse: () => MediaKind.photo,
        ),
        label: label,
        meta: meta,
      );
}
