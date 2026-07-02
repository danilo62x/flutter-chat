import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/data/services/chat_api_service.dart';
import 'package:chat/ui/features/chat/view_models/chat_list_view_model.dart';
import 'package:chat/ui/features/chat/views/chat_list_screen.dart';

Widget _wrap() => MaterialApp(
      home: ChangeNotifierProvider(
        create: (_) => ChatListViewModel(
          repository: ChatRepository(api: ChatApiService()),
        ),
        child: const ChatListScreen(),
      ),
    );

void main() {
  testWidgets('renders chat list with header and conversations', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(500, 1200);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap());
    await tester.pump();

    expect(find.text('Mensagens'), findsOneWidget);
    expect(find.text('Mariana Alves'), findsOneWidget);
  });

  testWidgets('shows the active-now strip and pinned/conversations sections',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(500, 1200);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap());
    await tester.pump();

    expect(find.text('Ativos agora'), findsOneWidget);
    expect(find.text('Fixadas'), findsOneWidget);
    expect(find.text('Conversas'), findsOneWidget);
  });
}
