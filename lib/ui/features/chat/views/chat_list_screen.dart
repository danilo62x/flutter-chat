import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:chat/domain/models/chat_thread.dart';
import 'package:chat/ui/core/widgets/app_widgets.dart';
import 'package:chat/ui/features/chat/view_models/chat_list_view_model.dart';

/// Conversations tab: active-now strip, quick filters, pinned + all threads.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChatListViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final active = vm.activeNow;
    final pinned = vm.pinned;
    final regular = vm.regular;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Mensagens'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Buscar',
          ),
          IconButton(
            onPressed: () => context.push('/new'),
            icon: const Icon(Icons.edit_square),
            tooltip: 'Nova mensagem',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: _SearchPill(unread: vm.totalUnread),
                  ),
                ),
                const SliverToBoxAdapter(child: _FilterChipsRow()),
                if (active.isNotEmpty)
                  SliverToBoxAdapter(child: _ActiveNowStrip(threads: active)),
                if (pinned.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(label: 'Fixadas'),
                  ),
                  SliverList.builder(
                    itemCount: pinned.length,
                    itemBuilder: (context, index) => ChatTile(
                      thread: pinned[index],
                      onTap: () => context.push('/chat/${pinned[index].id}'),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(
                  child: SectionHeader(label: 'Conversas'),
                ),
                SliverList.separated(
                  itemCount: regular.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 84,
                    endIndent: 16,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  itemBuilder: (context, index) {
                    final thread = regular[index];
                    return ChatTile(
                      thread: thread,
                      onTap: () => context.push('/chat/${thread.id}'),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 96)),
              ],
            );

            if (constraints.maxWidth > 640) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: content,
                ),
              );
            }
            return content;
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/new'),
        elevation: 0,
        child: const Icon(Icons.chat_bubble_rounded),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: scheme.onSurfaceVariant, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Buscar em conversas',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          if (unread > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$unread novas',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: scheme.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow();

  @override
  Widget build(BuildContext context) {
    const filters = <String>['Todas', 'Não lidas', 'Grupos', 'Favoritas'];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => ChoiceChip(
          label: Text(filters[index]),
          selected: index == 0,
          onSelected: (_) {},
          labelStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ActiveNowStrip extends StatelessWidget {
  const _ActiveNowStrip({required this.threads});

  final List<ChatThread> threads;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(label: 'Ativos agora'),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: threads.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                ActiveNowAvatar(thread: threads[index]),
          ),
        ),
      ],
    );
  }
}
