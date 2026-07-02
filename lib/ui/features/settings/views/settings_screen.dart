import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chat/ui/core/widgets/app_widgets.dart';
import 'package:chat/ui/features/settings/view_models/settings_view_model.dart';

/// Settings tab: profile header plus account, privacy, notification and
/// appearance sections built from switches and tiles.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Configurações'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search_rounded)),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final body = ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                const _ProfileHeader(),
                const SizedBox(height: 8),
                const SectionHeader(label: 'Conta'),
                _Card(
                  children: [
                    _tile(Icons.key_rounded, 'Privacidade',
                        'Bloqueados, tempo limite'),
                    _divider(context),
                    _tile(Icons.security_rounded, 'Segurança',
                        'Verificação em duas etapas'),
                    _divider(context),
                    _tile(Icons.sync_alt_rounded, 'Alterar número',
                        'Migre suas conversas'),
                  ],
                ),
                const SectionHeader(label: 'Privacidade'),
                _Card(
                  children: [
                    SwitchListTile(
                      value: vm.readReceipts,
                      onChanged: vm.toggleReadReceipts,
                      secondary: const Icon(Icons.done_all_rounded),
                      title: const Text('Confirmação de leitura'),
                    ),
                    _divider(context),
                    SwitchListTile(
                      value: vm.onlineStatus,
                      onChanged: vm.toggleOnlineStatus,
                      secondary: const Icon(Icons.visibility_rounded),
                      title: const Text('Mostrar status online'),
                    ),
                  ],
                ),
                const SectionHeader(label: 'Notificações'),
                _Card(
                  children: [
                    SwitchListTile(
                      value: vm.notifications,
                      onChanged: vm.toggleNotifications,
                      secondary: const Icon(Icons.notifications_active_rounded),
                      title: const Text('Notificações'),
                    ),
                    _divider(context),
                    SwitchListTile(
                      value: vm.sounds,
                      onChanged: vm.toggleSounds,
                      secondary: const Icon(Icons.volume_up_rounded),
                      title: const Text('Sons das mensagens'),
                    ),
                    _divider(context),
                    SwitchListTile(
                      value: vm.wifiAutoDownload,
                      onChanged: vm.toggleWifiAutoDownload,
                      secondary: const Icon(Icons.wifi_rounded),
                      title: const Text('Download automático no Wi-Fi'),
                    ),
                  ],
                ),
                const SectionHeader(label: 'Aparência'),
                _Card(
                  children: [
                    SwitchListTile(
                      value: vm.darkMode,
                      onChanged: vm.toggleDarkMode,
                      secondary: const Icon(Icons.dark_mode_rounded),
                      title: const Text('Tema escuro'),
                      subtitle: const Text('Reduz o brilho da interface'),
                    ),
                    _divider(context),
                    _tile(Icons.wallpaper_rounded, 'Papel de parede',
                        'Personalize o fundo das conversas'),
                  ],
                ),
                const SizedBox(height: 12),
                const _LogoutTile(),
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
      ),
    );
  }

  Widget _tile(IconData icon, String title, String subtitle) => _SettingTile(
        icon: icon,
        title: title,
        subtitle: subtitle,
      );

  Widget _divider(BuildContext context) => Divider(
        height: 1,
        indent: 56,
        color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
      );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const InitialsAvatar(name: 'André Ramos', radius: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'André Ramos',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Disponível',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.qr_code_rounded),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(children: children),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      leading: Icon(icon, color: scheme.onSurfaceVariant),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {},
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(Icons.logout_rounded, color: scheme.error),
          title: Text(
            'Sair da conta',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: scheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () {},
        ),
      ),
    );
  }
}
