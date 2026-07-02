import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:chat/domain/models/contact.dart';
import 'package:chat/ui/core/widgets/app_widgets.dart';
import 'package:chat/ui/features/new_message/view_models/contacts_view_model.dart';

/// "New message" screen reached via `/new` (pushed).
///
/// Search field, quick actions (new group/contact) and the alphabetically
/// grouped address book.
class NewMessageScreen extends StatelessWidget {
  const NewMessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ContactsViewModel>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final grouped = vm.grouped;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Nova mensagem'),
            Text(
              '${vm.contacts.length} contatos · ${vm.onlineCount} online',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final content = CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                    onChanged: vm.search,
                    decoration: const InputDecoration(
                      hintText: 'Buscar nome ou número',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _QuickRows()),
              for (final entry in grouped.entries) ...[
                SliverToBoxAdapter(child: _LetterHeader(letter: entry.key)),
                SliverList.builder(
                  itemCount: entry.value.length,
                  itemBuilder: (context, index) =>
                      _ContactTile(contact: entry.value[index]),
                ),
              ],
              if (grouped.isEmpty)
                const SliverToBoxAdapter(child: _EmptyState()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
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
    );
  }
}

class _QuickRows extends StatelessWidget {
  const _QuickRows();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _QuickRow(icon: Icons.group_add_rounded, label: 'Novo grupo'),
        _QuickRow(icon: Icons.person_add_alt_1_rounded, label: 'Novo contato'),
        _QuickRow(icon: Icons.groups_2_rounded, label: 'Nova comunidade'),
      ],
    );
  }
}

class _QuickRow extends StatelessWidget {
  const _QuickRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: scheme.primary,
        child: Icon(icon, color: scheme.onPrimary),
      ),
      title: Text(
        label,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      onTap: () {},
    );
  }
}

class _LetterHeader extends StatelessWidget {
  const _LetterHeader({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Text(
        letter,
        style: text.titleSmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      leading: InitialsAvatar(
        name: contact.name,
        radius: 24,
        showOnlineDot: contact.isOnline,
      ),
      title: Text(
        contact.name,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        contact.about,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      onTap: () => context.push('/chat/${contact.id}'),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 48, color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            'Nenhum contato encontrado',
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
