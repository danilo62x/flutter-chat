import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:chat/data/models/call_entry_api_model.dart';
import 'package:chat/data/models/chat_thread_api_model.dart';
import 'package:chat/data/models/contact_api_model.dart';
import 'package:chat/data/models/group_api_model.dart';
import 'package:chat/data/models/media_item_api_model.dart';

/// Stateless service wrapping the chat HTTP endpoints.
class ChatApiService {
  ChatApiService({http.Client? client, this.baseUrl = 'https://api.example.com'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  /// Fetches the list of conversation threads from the backend (GET demo).
  Future<List<ChatThreadApiModel>> fetchThreads() async {
    final decoded = await _getList('/chat/threads');
    return decoded
        .map((e) => ChatThreadApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches the group conversations (GET demo).
  Future<List<GroupApiModel>> fetchGroups() async {
    final decoded = await _getList('/chat/groups');
    return decoded
        .map((e) => GroupApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches the call history (GET demo).
  Future<List<CallEntryApiModel>> fetchCalls() async {
    final decoded = await _getList('/chat/calls');
    return decoded
        .map((e) => CallEntryApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches the address book (GET demo).
  Future<List<ContactApiModel>> fetchContacts() async {
    final decoded = await _getList('/chat/contacts');
    return decoded
        .map((e) => ContactApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches shared media/documents (GET demo).
  Future<List<MediaItemApiModel>> fetchMedia() async {
    final decoded = await _getList('/chat/media');
    return decoded
        .map((e) => MediaItemApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<dynamic>> _getList(String path) async {
    final response = await _client.get(
      Uri.parse('$baseUrl$path'),
      headers: const {'Accept': 'application/json'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load $path (${response.statusCode})');
    }
    return jsonDecode(response.body) as List<dynamic>;
  }
}
