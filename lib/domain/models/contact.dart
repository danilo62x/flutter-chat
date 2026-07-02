/// A person the user can chat or start a conversation with (clean domain model).
class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.about,
    this.isOnline = false,
    this.lastSeen = '',
  });

  final String id;
  final String name;
  final String phone;

  /// Short status/bio line, e.g. `Disponível`.
  final String about;
  final bool isOnline;

  /// Human label for presence when offline, e.g. `há 5 min`.
  final String lastSeen;

  /// Section letter used to group contacts alphabetically.
  String get sectionLetter =>
      name.isEmpty ? '#' : name.trim()[0].toUpperCase();
}
