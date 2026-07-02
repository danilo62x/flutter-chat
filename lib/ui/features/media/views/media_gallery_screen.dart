import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chat/domain/models/media_item.dart';
import 'package:chat/ui/core/widgets/app_widgets.dart';
import 'package:chat/ui/features/media/view_models/media_view_model.dart';

/// Shared media gallery reached via `/media` (pushed).
///
/// A responsive grid of gradient thumbnails (no network images) with category
/// filters and item counts.
class MediaGalleryScreen extends StatelessWidget {
  const MediaGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MediaViewModel>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text('Mídia compartilhada'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search_rounded)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert_rounded)),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width > 900
                ? 5
                : width > 640
                    ? 4
                    : 3;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _StatsRow(vm: vm)),
                const SliverToBoxAdapter(child: _CategoryChips()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => MediaThumb(item: vm.items[index]),
                      childCount: vm.items.length,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.vm});

  final MediaViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          _StatCard(
            icon: Icons.photo_rounded,
            label: 'Fotos',
            count: vm.countOf(MediaKind.photo),
          ),
          const SizedBox(width: 10),
          _StatCard(
            icon: Icons.play_circle_rounded,
            label: 'Vídeos',
            count: vm.countOf(MediaKind.video),
          ),
          const SizedBox(width: 10),
          _StatCard(
            icon: Icons.description_rounded,
            label: 'Docs',
            count: vm.countOf(MediaKind.document),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    const cats = <String>['Recentes', 'Fotos', 'Vídeos', 'Docs', 'Links'];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: cats.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => ChoiceChip(
          label: Text(cats[index]),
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
