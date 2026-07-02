/// Type of a shared media/document item (drives its icon and gradient).
enum MediaKind { photo, video, document, link, audio }

/// A piece of shared media/attachment in the gallery (clean domain model).
class MediaItem {
  const MediaItem({
    required this.id,
    required this.kind,
    required this.label,
    this.meta = '',
  });

  final String id;
  final MediaKind kind;

  /// Human title, e.g. `IMG_2043` or `Proposta.pdf`.
  final String label;

  /// Secondary detail, e.g. `2,4 MB` or `0:42`.
  final String meta;
}
