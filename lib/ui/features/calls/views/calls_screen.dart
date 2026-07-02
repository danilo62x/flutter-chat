import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chat/domain/models/call_entry.dart';
import 'package:chat/ui/core/widgets/app_widgets.dart';
import 'package:chat/ui/features/calls/view_models/calls_view_model.dart';

/// Calls tab: recent call history with incoming/outgoing/missed indicators.
class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CallsViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Chamadas'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search_rounded)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert_rounded)),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: _CreateLinkTile()),
                SliverToBoxAdapter(
                  child: SectionHeader(
                    label: vm.missedCount > 0
                        ? 'Recentes · ${vm.missedCount} perdidas'
                        : 'Recentes',
                  ),
                ),
                SliverList.separated(
                  itemCount: vm.calls.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 84,
                    endIndent: 16,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  itemBuilder: (context, index) =>
                      _CallTile(call: vm.calls[index]),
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
        onPressed: () {},
        elevation: 0,
        child: const Icon(Icons.dialpad_rounded),
      ),
    );
  }
}

class _CreateLinkTile extends StatelessWidget {
  const _CreateLinkTile();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: ListTile(
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: scheme.primary.withValues(alpha: 0.14),
          child: Icon(Icons.link_rounded, color: scheme.primary),
        ),
        title: Text(
          'Criar link de chamada',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Compartilhe um link para uma chamada',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        onTap: () {},
      ),
    );
  }
}

class _CallTile extends StatelessWidget {
  const _CallTile({required this.call});

  final CallEntry call;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final missed = call.isMissed;

    final (IconData dirIcon, Color dirColor) = switch (call.direction) {
      CallDirection.incoming => (Icons.call_received_rounded, const Color(0xFF2ECC71)),
      CallDirection.outgoing => (Icons.call_made_rounded, const Color(0xFF2ECC71)),
      CallDirection.missed => (Icons.call_missed_rounded, scheme.error),
    };

    final title = call.count > 1 ? '${call.name} (${call.count})' : call.name;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: InitialsAvatar(name: call.name, radius: 26),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: missed ? scheme.error : scheme.onSurface,
        ),
      ),
      subtitle: Row(
        children: [
          Icon(dirIcon, size: 16, color: dirColor),
          const SizedBox(width: 6),
          Text(
            call.time,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
      trailing: IconButton(
        onPressed: () {},
        icon: Icon(
          call.isVideo ? Icons.videocam_rounded : Icons.call_rounded,
          color: scheme.primary,
        ),
      ),
    );
  }
}
