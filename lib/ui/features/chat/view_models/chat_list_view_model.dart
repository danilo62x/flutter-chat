import 'package:flutter/foundation.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/domain/models/chat_thread.dart';

/// Presentation state for the chat list screen (MVVM).
///
/// Seeds its data synchronously in the constructor so the screen always has
/// content to render (including in the screenshot test).
class ChatListViewModel extends ChangeNotifier {
  ChatListViewModel({required ChatRepository repository})
      : _repository = repository {
    _threads = _repository.seed();
  }

  final ChatRepository _repository;

  late List<ChatThread> _threads;
  List<ChatThread> get threads => List<ChatThread>.unmodifiable(_threads);

  /// Pinned conversations, shown above the rest.
  List<ChatThread> get pinned =>
      _threads.where((t) => t.isPinned).toList(growable: false);

  /// Everything that is not pinned.
  List<ChatThread> get regular =>
      _threads.where((t) => !t.isPinned).toList(growable: false);

  /// The subset shown in the horizontal "active now" strip.
  List<ChatThread> get activeNow =>
      _threads.where((t) => t.isOnline).toList(growable: false);

  int get totalUnread => _threads.fold(0, (sum, t) => sum + t.unreadCount);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Real async path: refresh from the repository (falls back to seed data).
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      _threads = await _repository.fetch();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
