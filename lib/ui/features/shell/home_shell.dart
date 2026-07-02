import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chat/data/repositories/chat_repository.dart';
import 'package:chat/ui/features/calls/view_models/calls_view_model.dart';
import 'package:chat/ui/features/calls/views/calls_screen.dart';
import 'package:chat/ui/features/chat/view_models/chat_list_view_model.dart';
import 'package:chat/ui/features/chat/views/chat_list_screen.dart';
import 'package:chat/ui/features/groups/view_models/groups_view_model.dart';
import 'package:chat/ui/features/groups/views/groups_screen.dart';
import 'package:chat/ui/features/settings/view_models/settings_view_model.dart';
import 'package:chat/ui/features/settings/views/settings_screen.dart';

/// App shell hosting the four primary tabs behind a Material 3 [NavigationBar].
///
/// Provides every tab's ViewModel so each screen renders seeded content, and
/// keeps the pushed routes (conversation, profile, new message, media) layered
/// on top via go_router.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
    this.initialIndex = 0,
  });

  final ChatRepository repository;
  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;

  static const _screens = <Widget>[
    ChatListScreen(),
    GroupsScreen(),
    CallsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ChatListViewModel(repository: widget.repository),
        ),
        ChangeNotifierProvider(
          create: (_) => GroupsViewModel(repository: widget.repository),
        ),
        ChangeNotifierProvider(
          create: (_) => CallsViewModel(repository: widget.repository),
        ),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: Scaffold(
        body: IndexedStack(index: _index, children: _screens),
        bottomNavigationBar: Builder(
          builder: (context) {
            final unread = context.watch<ChatListViewModel>().totalUnread;
            final groupUnread = context.watch<GroupsViewModel>().totalUnread;
            final missed = context.watch<CallsViewModel>().missedCount;
            return NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                NavigationDestination(
                  icon: _badge(const Icon(Icons.chat_bubble_outline_rounded), unread),
                  selectedIcon:
                      _badge(const Icon(Icons.chat_bubble_rounded), unread),
                  label: 'Conversas',
                ),
                NavigationDestination(
                  icon: _badge(const Icon(Icons.groups_2_outlined), groupUnread),
                  selectedIcon:
                      _badge(const Icon(Icons.groups_2_rounded), groupUnread),
                  label: 'Grupos',
                ),
                NavigationDestination(
                  icon: _badge(const Icon(Icons.call_outlined), missed),
                  selectedIcon: _badge(const Icon(Icons.call_rounded), missed),
                  label: 'Chamadas',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: 'Config',
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _badge(Widget child, int count) {
    if (count <= 0) return child;
    return Badge(label: Text('$count'), child: child);
  }
}
