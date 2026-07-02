import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/data/services/chat_api_service.dart';
import 'package:chat/domain/models/chat_thread.dart';
import 'package:chat/ui/features/chat/views/conversation_screen.dart';
import 'package:chat/ui/features/media/view_models/media_view_model.dart';
import 'package:chat/ui/features/media/views/media_gallery_screen.dart';
import 'package:chat/ui/features/new_message/view_models/contacts_view_model.dart';
import 'package:chat/ui/features/new_message/views/new_message_screen.dart';
import 'package:chat/ui/features/profile/views/contact_profile_screen.dart';
import 'package:chat/ui/features/shell/home_shell.dart';

/// App-wide repository (composition root). In a bigger app register this in a
/// DI container such as `get_it` or a top-level `MultiProvider`.
final ChatRepository _chatRepository = ChatRepository(api: ChatApiService());

/// Declarative navigation with go_router: a bottom-nav shell plus pushed
/// detail routes for conversations, profiles, the contact picker and media.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => HomeShell(repository: _chatRepository),
    ),
    GoRoute(
      path: '/chat/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final ChatThread? thread = _chatRepository.threadById(id);
        if (thread == null) {
          return const Scaffold(
            body: Center(child: Text('Conversa não encontrada')),
          );
        }
        return ConversationScreen(thread: thread);
      },
    ),
    GoRoute(
      path: '/profile/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ContactProfileScreen(
          contact: _chatRepository.contactById(id),
          media: _chatRepository.sharedMedia(),
        );
      },
    ),
    GoRoute(
      path: '/new',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ContactsViewModel(repository: _chatRepository),
        child: const NewMessageScreen(),
      ),
    ),
    GoRoute(
      path: '/media',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => MediaViewModel(repository: _chatRepository),
        child: const MediaGalleryScreen(),
      ),
    ),
  ],
);
