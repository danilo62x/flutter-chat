import 'package:flutter/foundation.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/domain/models/call_entry.dart';

/// Presentation state for the Calls tab (MVVM).
///
/// Seeds synchronously in the constructor so the screen always has content.
class CallsViewModel extends ChangeNotifier {
  CallsViewModel({required ChatRepository repository})
      : _repository = repository {
    _calls = _repository.seedCalls();
  }

  final ChatRepository _repository;

  late List<CallEntry> _calls;
  List<CallEntry> get calls => List<CallEntry>.unmodifiable(_calls);

  int get missedCount => _calls.where((c) => c.isMissed).length;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Real async path: refresh from the repository (falls back to seed data).
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      _calls = await _repository.fetchCalls();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
