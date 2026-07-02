import 'package:flutter/material.dart';

import 'package:chat/domain/models/chat_thread.dart';
import 'package:chat/domain/models/media_item.dart';

/// Deterministic avatar palette (no network images). A name always maps to the
/// same color, giving each contact a stable identity across the app.
const List<Color> _avatarPalette = <Color>[
  Color(0xFF1466D6),
  Color(0xFF7B4DFF),
  Color(0xFF00A389),
  Color(0xFFE0567A),
  Color(0xFFF08A24),
  Color(0xFF2AA7E0),
  Color(0xFFB0574D),
  Color(0xFF5C8A2E),
];

/// Deterministic two-stop gradients used for media tiles and headers.
const List<List<Color>> _gradientPalette = <List<Color>>[
  <Color>[Color(0xFF1466D6), Color(0xFF2AA7E0)],
  <Color>[Color(0xFF7B4DFF), Color(0xFFE0567A)],
  <Color>[Color(0xFF00A389), Color(0xFF5C8A2E)],
  <Color>[Color(0xFFF08A24), Color(0xFFE0567A)],
  <Color>[Color(0xFF2AA7E0), Color(0xFF7B4DFF)],
  <Color>[Color(0xFFE0567A), Color(0xFFF08A24)],
];

int _hashOf(String value) {
  var hash = 0;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

/// Picks a stable color for [name] from the palette.
Color colorForName(String name) {
  if (name.isEmpty) return _avatarPalette.first;
  return _avatarPalette[_hashOf(name) % _avatarPalette.length];
}

/// Picks a stable gradient for [key] from the gradient palette.
List<Color> gradientForKey(String key) =>
    _gradientPalette[_hashOf(key) % _gradientPalette.length];

/// Up to two uppercase initials from [name] (e.g. "Mariana Alves" -> "MA").
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
}

/// First name only, used under the "active now" avatars.
String firstNameOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.isEmpty ? name : parts.first;
}

/// Circular avatar showing colored initials, with an optional online dot.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.radius = 26,
    this.showOnlineDot = false,
  });

  final String name;
  final double radius;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = colorForName(name);
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.18),
      child: Text(
        initialsOf(name),
        style: TextStyle(
          fontFamily: 'Roboto',
          color: color,
          fontSize: radius * 0.66,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (!showOnlineDot) return avatar;

    final dot = radius * 0.42;
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        children: [
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71),
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A cluster of overlapping initials avatars used to represent a group.
class StackedAvatars extends StatelessWidget {
  const StackedAvatars({
    super.key,
    required this.names,
    this.radius = 22,
    this.max = 3,
  });

  final List<String> names;
  final double radius;
  final int max;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = names.take(max).toList();
    final overlap = radius * 0.85;
    final width = radius * 2 + (shown.length - 1) * overlap;

    return SizedBox(
      width: width.clamp(radius * 2, double.infinity),
      height: radius * 2,
      child: Stack(
        children: <Widget>[
          for (var i = shown.length - 1; i >= 0; i--)
            Positioned(
              left: i * overlap,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                ),
                child: InitialsAvatar(name: shown[i], radius: radius - 2),
              ),
            ),
        ],
      ),
    );
  }
}

/// A single contact chip in the horizontal "active now" strip.
class ActiveNowAvatar extends StatelessWidget {
  const ActiveNowAvatar({super.key, required this.thread});

  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 68,
      child: Column(
        children: [
          InitialsAvatar(name: thread.name, radius: 30, showOnlineDot: true),
          const SizedBox(height: 6),
          Text(
            firstNameOf(thread.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Read-receipt check marks for an outgoing message.
class MessageStatusTicks extends StatelessWidget {
  const MessageStatusTicks({super.key, required this.status, this.color});

  final MessageStatus status;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final icon = status == MessageStatus.sent
        ? Icons.check_rounded
        : Icons.done_all_rounded;
    final tint = status == MessageStatus.read ? const Color(0xFF53BDEB) : base;
    return Icon(icon, size: 16, color: tint);
  }
}

/// A conversation row: avatar, name, last-message preview, time and unread badge.
class ChatTile extends StatelessWidget {
  const ChatTile({super.key, required this.thread, this.onTap});

  final ChatThread thread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final unread = thread.hasUnread;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InitialsAvatar(
              name: thread.name,
              radius: 28,
              showOnlineDot: thread.isOnline,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (thread.lastStatus != null) ...[
                        MessageStatusTicks(status: thread.lastStatus!),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          thread.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            color: unread
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                unread ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  thread.time,
                  style: text.labelSmall?.copyWith(
                    color: unread ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (thread.isMuted)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.volume_off_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (thread.isPinned && !unread)
                      Icon(
                        Icons.push_pin_rounded,
                        size: 15,
                        color: scheme.onSurfaceVariant,
                      ),
                    if (unread)
                      Container(
                        constraints:
                            const BoxConstraints(minWidth: 22, minHeight: 22),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: thread.isMuted
                              ? scheme.outline
                              : scheme.primary,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Center(
                          child: Text(
                            '${thread.unreadCount}',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: scheme.onPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else if (!thread.isMuted && !thread.isPinned)
                      const SizedBox(height: 22),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A chat bubble: incoming aligns left (neutral), outgoing aligns right (primary).
/// Renders text, image/location, file and voice attachments plus read receipts.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final me = message.fromMe;

    final bg = me ? scheme.primary : scheme.surfaceContainerHighest;
    final fg = me ? scheme.onPrimary : scheme.onSurface;
    final timeColor =
        me ? scheme.onPrimary.withValues(alpha: 0.7) : scheme.onSurfaceVariant;

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(me ? 18 : 4),
      bottomRight: Radius.circular(me ? 4 : 18),
    );

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        padding: message.kind == MessageKind.image
            ? const EdgeInsets.all(6)
            : const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(color: bg, borderRadius: radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.kind == MessageKind.image)
              _ImageAttachment(message: message)
            else if (message.kind == MessageKind.file)
              _FileAttachment(message: message, me: me)
            else if (message.kind == MessageKind.voice)
              _VoiceAttachment(message: message, me: me)
            else
              Text(message.text, style: text.bodyLarge?.copyWith(color: fg)),
            Padding(
              padding: EdgeInsets.only(
                top: 3,
                left: message.kind == MessageKind.image ? 6 : 0,
                right: message.kind == MessageKind.image ? 4 : 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.time,
                    style: text.labelSmall?.copyWith(color: timeColor),
                  ),
                  if (me) ...[
                    const SizedBox(width: 4),
                    MessageStatusTicks(status: message.status, color: timeColor),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageAttachment extends StatelessWidget {
  const _ImageAttachment({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final colors = gradientForKey(message.attachmentLabel + message.id);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 220,
        height: 150,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Center(
              child: Icon(Icons.location_on_rounded, color: Colors.white, size: 44),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              child: Row(
                children: [
                  const Icon(Icons.place_outlined, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    message.attachmentLabel,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileAttachment extends StatelessWidget {
  const _FileAttachment({required this.message, required this.me});

  final Message message;
  final bool me;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = me ? scheme.onPrimary : scheme.onSurface;
    final sub = me ? scheme.onPrimary.withValues(alpha: 0.75) : scheme.onSurfaceVariant;
    final chipBg = me
        ? scheme.onPrimary.withValues(alpha: 0.18)
        : scheme.primary.withValues(alpha: 0.14);

    return SizedBox(
      width: 210,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.description_rounded, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.attachmentLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: fg,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message.attachmentMeta,
                  style: TextStyle(fontFamily: 'Roboto', color: sub, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceAttachment extends StatelessWidget {
  const _VoiceAttachment({required this.message, required this.me});

  final Message message;
  final bool me;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = me ? scheme.onPrimary : scheme.onSurface;
    final bars = <int>[8, 16, 22, 12, 26, 18, 10, 20, 14, 24, 9, 15];

    return SizedBox(
      width: 208,
      child: Row(
        children: [
          Icon(Icons.play_arrow_rounded, color: fg, size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 26,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  for (final h in bars)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        height: h.toDouble(),
                        decoration: BoxDecoration(
                          color: fg.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            message.attachmentMeta,
            style: TextStyle(fontFamily: 'Roboto', color: fg, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Icon shown for a media kind.
IconData iconForMediaKind(MediaKind kind) {
  switch (kind) {
    case MediaKind.photo:
      return Icons.photo_rounded;
    case MediaKind.video:
      return Icons.play_circle_rounded;
    case MediaKind.document:
      return Icons.description_rounded;
    case MediaKind.link:
      return Icons.link_rounded;
    case MediaKind.audio:
      return Icons.graphic_eq_rounded;
  }
}

/// A gradient thumbnail (no network image) used in the media gallery/grid.
class MediaThumb extends StatelessWidget {
  const MediaThumb({super.key, required this.item, this.showLabel = true});

  final MediaItem item;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colors = gradientForKey(item.label + item.id);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Icon(
                iconForMediaKind(item.kind),
                color: Colors.white.withValues(alpha: 0.95),
                size: 34,
              ),
            ),
            if (item.meta.isNotEmpty)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.meta,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (showLabel)
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small uppercase section header used above list sections.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.label, this.padding});

  final String label;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Text(
        label,
        style: text.titleSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
