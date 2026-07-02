import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:chat/domain/models/contact.dart';
import 'package:chat/domain/models/media_item.dart';
import 'package:chat/ui/core/widgets/app_widgets.dart';

/// Contact profile reached via `/profile/:id` (pushed).
///
/// Big initials avatar, quick actions (message/call/video/mute), contact info,
/// a shared-media strip and destructive actions (block/report).
class ContactProfileScreen extends StatelessWidget {
  const ContactProfileScreen({
    super.key,
    required this.contact,
    required this.media,
  });

  final Contact contact;
  final List<MediaItem> media;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final body = ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _Header(contact: contact),
              const SizedBox(height: 16),
              _QuickActions(contact: contact),
              const SizedBox(height: 20),
              const SectionHeader(label: 'Informações'),
              _InfoCard(contact: contact),
              const SizedBox(height: 16),
              _SharedMedia(media: media),
              const SizedBox(height: 16),
              const _SettingsCard(),
              const SizedBox(height: 16),
              _DangerCard(name: firstNameOf(contact.name)),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  contact.phone,
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          );

          if (constraints.maxWidth > 640) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: body,
              ),
            );
          }
          return body;
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        InitialsAvatar(name: contact.name, radius: 52),
        const SizedBox(height: 14),
        Text(
          contact.name,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (contact.isOnline) ...[
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF2ECC71),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              contact.isOnline
                  ? 'Online agora'
                  : 'Visto por último ${contact.lastSeen}',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _ActionButton(
            icon: Icons.chat_bubble_rounded,
            label: 'Mensagem',
            onTap: () => context.push('/chat/${contact.id}'),
          ),
          _ActionButton(icon: Icons.call_rounded, label: 'Ligar', onTap: () {}),
          _ActionButton(
            icon: Icons.videocam_rounded,
            label: 'Vídeo',
            onTap: () {},
          ),
          _ActionButton(
            icon: Icons.notifications_off_rounded,
            label: 'Silenciar',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: scheme.primary),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.info_outline_rounded,
                title: contact.about,
                subtitle: 'Recado',
              ),
              Divider(
                height: 1,
                indent: 56,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              _InfoRow(
                icon: Icons.phone_outlined,
                title: contact.phone,
                subtitle: 'Celular',
                trailing: Icon(
                  Icons.message_rounded,
                  color: scheme.primary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      leading: Icon(icon, color: scheme.onSurfaceVariant),
      title: Text(
        title,
        style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      trailing: trailing,
    );
  }
}

class _SharedMedia extends StatelessWidget {
  const _SharedMedia({required this.media});

  final List<MediaItem> media;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mídia, links e docs',
                style: text.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: () => context.push('/media'),
                child: Row(
                  children: [
                    Text(
                      'Ver tudo',
                      style: text.labelMedium?.copyWith(color: scheme.primary),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.primary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: media.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => SizedBox(
              width: 92,
              child: MediaThumb(item: media[index], showLabel: false),
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            SwitchListTile(
              value: false,
              onChanged: (_) {},
              secondary: Icon(
                Icons.notifications_off_outlined,
                color: scheme.onSurfaceVariant,
              ),
              title: const Text('Silenciar notificações'),
            ),
            Divider(
              height: 1,
              indent: 56,
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
            ListTile(
              leading: Icon(
                Icons.star_outline_rounded,
                color: scheme.onSurfaceVariant,
              ),
              title: const Text('Mensagens favoritas'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _DangerCard extends StatelessWidget {
  const _DangerCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.block_rounded, color: scheme.error),
              title: Text(
                'Bloquear $name',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {},
            ),
            Divider(
              height: 1,
              indent: 56,
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
            ListTile(
              leading: Icon(Icons.thumb_down_outlined, color: scheme.error),
              title: Text(
                'Denunciar $name',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
