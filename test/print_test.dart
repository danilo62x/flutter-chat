import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:chat/core/theme.dart';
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

import 'golden_utils.dart';

typedef PageBuilder = Widget Function();

/// Renders every screen at phone resolution in light then dark themes and
/// writes real PNGs to `screenshots/chat.png`, `-2` .. `-16`:
///
///   flutter test test/print_test.dart
void main() {
  final ChatRepository repo = ChatRepository(api: ChatApiService());
  final ChatThread thread = repo.threadById('1')!;

  final pages = <(String, PageBuilder)>[
    ('Conversas', () => HomeShell(repository: repo)),
    ('Conversa', () => ConversationScreen(thread: thread)),
    (
      'Perfil',
      () => ContactProfileScreen(
            contact: repo.contactById('1'),
            media: repo.sharedMedia(),
          ),
    ),
    (
      'Nova mensagem',
      () => ChangeNotifierProvider(
            create: (_) => ContactsViewModel(repository: repo),
            child: const NewMessageScreen(),
          ),
    ),
    ('Grupos', () => HomeShell(repository: repo, initialIndex: 1)),
    ('Chamadas', () => HomeShell(repository: repo, initialIndex: 2)),
    (
      'Midia',
      () => ChangeNotifierProvider(
            create: (_) => MediaViewModel(repository: repo),
            child: const MediaGalleryScreen(),
          ),
    ),
    ('Configuracoes', () => HomeShell(repository: repo, initialIndex: 3)),
  ];

  testWidgets('chat screenshots (claro+escuro)', (tester) async {
    await loadGoldenFonts();
    tester.binding.focusManager.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    var idx = 0;
    for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
      for (final page in pages) {
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: page.$2(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));

        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3.0);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final suffix = idx == 0 ? '' : '-${idx + 1}';
          final file = File('screenshots/chat$suffix.png');
          await file.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
        });
        idx++;
      }
    }
  });
}
