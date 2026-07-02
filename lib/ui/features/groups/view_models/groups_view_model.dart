import 'package:flutter/foundation.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/domain/models/group.dart';

/// Presentation state for the Groups tab (MVVM).
///
/// Seeds synchronously in the constructor so the screen always has content.
class GroupsViewModel extends ChangeNotifier {
  GroupsViewModel({required ChatRepository repository})
      : _repository = repository {
    _groups = _repository.seedGroups();
  }

  final ChatRepository _repository;

  late List<Group> _groups;
  List<Group> get groups => List<Group>.unmodifiable(_groups);

  int get totalUnread => _groups.fold(0, (sum, g) => sum + g.unreadCount);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Real async path: refresh from the repository (falls back to seed data).
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      _groups = await _repository.fetchGroups();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
