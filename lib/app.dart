import 'package:flutter/material.dart';

import 'package:chat/core/router.dart';
import 'package:chat/core/theme.dart';

/// Root widget. Wires the Material 3 theme with declarative routing (go_router).
class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Chat Template',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: appRouter,
    );
  }
}
