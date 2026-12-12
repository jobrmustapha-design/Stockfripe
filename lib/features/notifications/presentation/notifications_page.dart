import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../partage/application/partage_providers.dart';
import '../../partage/domain/journal_article.dart';
import '../../stock/application/rappels_repost_provider.dart';
import '../../stock/application/reposts_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../../stock/domain/rappels_repost.dart';
import '../application/notifications_provider.dart';
import '../domain/notification_locale.dart';

IconData _iconeType(TypeNotification type) {
  return switch (type) {
    TypeNotification.stockDormant => Icons.hourglass_bottom_outlined,
    TypeNotification.objectif => Icons.flag_outlined,
    TypeNotification.dac7 => Icons.receipt_long_outlined,
    TypeNotification.bilanHebdo => Icons.bar_chart_outlined,
    TypeNotification.sauvegarde => Icons.backup_outlined,
    TypeNotification.repostPlanifie => Icons.schedule_outlined,
    TypeNotification.campagneSoldes => Icons.local_offer_outlined,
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
              const EtatVideIllustre(
                icone: Icons.notifications_none_outlined,
                titre: 'Rien à signaler',
                message:
                    'Stock dormant, objectif, seuils DAC7 et bilan '
                    'hebdomadaire apparaîtront ici.',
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
                        fontFamily: 'Roboto',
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
            const _SectionRappelsRepost(),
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

/// Rappels de repost planifiés (étape 25, V15) : échus et à venir,
/// « Fait » enregistre le repost (dormance repoussée, journal) et
/// efface le rappel.
class _SectionRappelsRepost extends ConsumerWidget {
  const _SectionRappelsRepost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rappels = ref.watch(rappelsRepostProvider);
    if (rappels.isEmpty) return const SizedBox.shrink();
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final parId = {for (final a in articles) a.id: a};
    final maintenant = DateTime.now();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppTokens.espaceM),
        Text('Reposts planifiés', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          key: const Key('rappels_repost_liste'),
          child: Column(
            children: [
              for (final rappel in rappels) ...[
                Builder(
                  builder: (context) {
                    final article = parId[rappel.articleId];
                    final vendu =
                        article == null ||
                        article.statut == StatutArticle.vendu.code;
                    final echeance = libelleEcheanceRappel(
                      rappel.echeance,
                      maintenant,
                    );
                    return ListTile(
                      key: Key('rappel_repost_${rappel.articleId}'),
                      leading: Icon(
                        rappel.estEchu(maintenant)
                            ? Icons.alarm_on_outlined
                            : Icons.schedule_outlined,
                      ),
                      title: Text(article?.nom ?? 'Article supprimé'),
                      subtitle: Text(
                        vendu
                            ? 'Vendu ou supprimé — rappel sans objet'
                            : 'Repost $echeance',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!vendu)
                            TextButton(
                              key: Key('rappel_fait_${rappel.articleId}'),
                              onPressed: () async {
                                await ref
                                    .read(repostsProvider.notifier)
                                    .marquerReposte(rappel.articleId);
                                await ref
                                    .read(journalArticleProvider.notifier)
                                    .enregistrer(
                                      articleId: rappel.articleId,
                                      type: TypeEvenementArticle.repost,
                                      detail:
                                          'Annonce repostée (rappel planifié)',
                                    );
                                await ref
                                    .read(rappelsRepostProvider.notifier)
                                    .effacer(rappel.articleId);
                              },
                              child: const Text('Fait'),
                            ),
                          IconButton(
                            key: Key('rappel_annuler_${rappel.articleId}'),
                            tooltip: 'Annuler le rappel',
                            icon: const Icon(Icons.close),
                            onPressed: () => ref
                                .read(rappelsRepostProvider.notifier)
                                .effacer(rappel.articleId),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
