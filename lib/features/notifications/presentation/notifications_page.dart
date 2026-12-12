import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../application/notifications_provider.dart';
import '../domain/notification_locale.dart';

IconData _iconeType(TypeNotification type) {
  return switch (type) {
    TypeNotification.stockDormant => Icons.hourglass_bottom_outlined,
    TypeNotification.objectif => Icons.flag_outlined,
    TypeNotification.dac7 => Icons.receipt_long_outlined,
    TypeNotification.bilanHebdo => Icons.bar_chart_outlined,
    TypeNotification.sauvegarde => Icons.backup_outlined,
  };
}

/// Cloche de notifications avec badge des non-lues (en-têtes d'écran).
class ClocheNotifications extends ConsumerWidget {
  const ClocheNotifications({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nonLues = ref.watch(notificationsNonLuesProvider);
    return IconButton(
      key: const Key('cloche_notifications'),
      tooltip: 'Notifications',
      onPressed: () => context.go('/notifications'),
      icon: Badge(
        isLabelVisible: nonLues > 0,
        label: Text('$nonLues'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

/// Centre de notifications (étape 13, V4) : alertes générées sur
/// l'appareil, réglages par type, lecture persistée.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final lues = ref.watch(notificationsLuesProvider);
    final reglages = ref.watch(reglagesNotificationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const TitreMarque('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              key: const Key('notifications_tout_lire'),
              onPressed: () => ref
                  .read(notificationsLuesProvider.notifier)
                  .toutMarquerLu(notifications.map((n) => n.cle)),
              child: const Text('Tout lire'),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            if (notifications.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: Column(
                    children: [
                      const IconeEtatVide(Icons.notifications_none_outlined),
                      const SizedBox(height: AppTokens.espaceM),
                      Text(
                        'Rien à signaler pour le moment. Stock dormant, '
                        'objectif, seuils DAC7 et bilan hebdomadaire '
                        'apparaîtront ici.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final n in notifications) ...[
                Card(
                  key: Key('notification_${n.cle}'),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: lues.contains(n.cle)
                          ? theme.colorScheme.surfaceContainerHighest
                          : AppTokens.pastilleOngletActifClair,
                      child: Icon(
                        _iconeType(n.type),
                        color: lues.contains(n.cle)
                            ? theme.colorScheme.onSurfaceVariant
                            : AppTokens.vertMarque,
                      ),
                    ),
                    title: Text(
                      n.titre,
                      style: TextStyle(
                        fontWeight: lues.contains(n.cle)
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(n.corps),
                    isThreeLine: true,
                    trailing: lues.contains(n.cle)
                        ? null
                        : const Icon(
                            Icons.circle,
                            size: 10,
                            color: AppTokens.vertMarque,
                          ),
                    onTap: () async {
                      await ref
                          .read(notificationsLuesProvider.notifier)
                          .marquerLue(n.cle);
                      if (context.mounted) context.go(n.route);
                    },
                  ),
                ),
                const SizedBox(height: AppTokens.espaceS),
              ],
            const SizedBox(height: AppTokens.espaceM),
            Text(
              'Réglages des notifications',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Column(
                children: [
                  for (final type in TypeNotification.values)
                    SwitchListTile(
                      key: Key('notification_reglage_${type.name}'),
                      secondary: Icon(_iconeType(type)),
                      title: Text(type.libelle),
                      subtitle: Text(type.description),
                      value: reglages[type] ?? true,
                      onChanged: (actif) => ref
                          .read(reglagesNotificationsProvider.notifier)
                          .basculer(type, actif),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            const Padding(
              padding: EdgeInsets.all(AppTokens.espaceS),
              child: Text(
                'Notifications générées sur votre appareil, sans compte '
                'ni serveur : aucune donnée ne quitte le téléphone. '
                'Les notifications système arriveront avec la '
                'publication sur les stores.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
