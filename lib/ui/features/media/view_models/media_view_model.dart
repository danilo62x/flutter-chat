import 'package:flutter/foundation.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/domain/models/media_item.dart';

/// Presentation state for the shared-media gallery (MVVM).
///
/// Seeds synchronously in the constructor so the grid always has content.
class MediaViewModel extends ChangeNotifier {
  MediaViewModel({required ChatRepository repository})
      : _repository = repository {
    _items = _repository.seedMedia();
  }

  final ChatRepository _repository;

  late List<MediaItem> _items;
  List<MediaItem> get items => List<MediaItem>.unmodifiable(_items);

  int countOf(MediaKind kind) => _items.where((m) => m.kind == kind).length;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Real async path: refresh from the repository (falls back to seed data).
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _repository.fetchMedia();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
