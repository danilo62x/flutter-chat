import 'package:flutter/foundation.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/domain/models/contact.dart';

/// Presentation state for the "New message" contact picker (MVVM).
///
/// Seeds synchronously in the constructor and supports client-side filtering.
class ContactsViewModel extends ChangeNotifier {
  ContactsViewModel({required ChatRepository repository})
      : _repository = repository {
    _all = List<Contact>.of(_repository.seedContacts())
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  final ChatRepository _repository;

  late List<Contact> _all;
  String _query = '';
  String get query => _query;

  /// Contacts matching the current query, alphabetically ordered.
  List<Contact> get contacts {
    if (_query.isEmpty) return List<Contact>.unmodifiable(_all);
    final q = _query.toLowerCase();
    return _all
        .where((c) => c.name.toLowerCase().contains(q))
        .toList(growable: false);
  }

  /// Contacts grouped by their leading letter, in a display-ready map.
  Map<String, List<Contact>> get grouped {
    final map = <String, List<Contact>>{};
    for (final c in contacts) {
      map.putIfAbsent(c.sectionLetter, () => <Contact>[]).add(c);
    }
    return map;
  }

  int get onlineCount => _all.where((c) => c.isOnline).length;

  void search(String value) {
    _query = value.trim();
    notifyListeners();
  }
}
