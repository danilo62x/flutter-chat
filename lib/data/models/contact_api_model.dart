import 'package:chat/domain/models/contact.dart';

/// Raw API model for a contact with manual JSON (de)serialization.
class ContactApiModel {
  const ContactApiModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.about,
    this.online = false,
    this.lastSeen = '',
  });

  final String id;
  final String name;
  final String phone;
  final String about;
  final bool online;
  final String lastSeen;

  factory ContactApiModel.fromJson(Map<String, dynamic> json) => ContactApiModel(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
        about: (json['about'] ?? json['status'] ?? '') as String,
        online: (json['online'] ?? false) as bool,
        lastSeen: (json['last_seen'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'phone': phone,
        'about': about,
        'online': online,
        'last_seen': lastSeen,
      };

  Contact toDomain() => Contact(
        id: id,
        name: name,
        phone: phone,
        about: about,
        isOnline: online,
        lastSeen: lastSeen,
      );
}
