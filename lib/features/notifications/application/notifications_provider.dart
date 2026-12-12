import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/database.dart';
import '../../compte/application/sauvegarde_auto_provider.dart';
import '../../dashboard/application/stats_providers.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../reglages/application/theme_prefs_provider.dart';
import '../../stock/application/rappels_repost_provider.dart';
import '../../stock/application/reposts_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../../stock/domain/dormants.dart';
import '../domain/notification_locale.dart';

const _cleReglages = 'notifications_reglages_v1';
const _cleLues = 'notifications_lues_v1';

/// Réglages par type de notification, persistés.
class ReglagesNotificationsNotifier extends Notifier<ReglagesNotifications> {
  @override
  ReglagesNotifications build() {
    final reglages = reglagesNotificationsDefaut();
    try {
      final brut = ref.read(sharedPrefsProvider).getString(_cleReglages);
      if (brut != null && brut.isNotEmpty) {
        final decode = jsonDecode(brut);
        if (decode is Map) {
          for (final e in decode.entries) {
            final type = TypeNotification.depuisNom(e.key as String?);
            if (type != null && e.value is bool) {
              reglages[type] = e.value as bool;
            }
          }
        }
      }
    } catch (_) {
      // Repli : tout activé.
    }
    return reglages;
  }

  Future<void> basculer(TypeNotification type, bool actif) async {
    state = {...state, type: actif};
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(
            _cleReglages,
            jsonEncode({for (final e in state.entries) e.key.name: e.value}),
          );
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final reglagesNotificationsProvider =
    NotifierProvider<ReglagesNotificationsNotifier, ReglagesNotifications>(
      ReglagesNotificationsNotifier.new,
    );

/// Clés des notifications lues, persistées.
class NotificationsLuesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    try {
      final liste =
          ref.read(sharedPrefsProvider).getStringList(_cleLues) ?? const [];
      return liste.toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> marquerLue(String cle) async {
    if (state.contains(cle)) return;
    state = {...state, cle};
    await _persister();
  }

  Future<void> toutMarquerLu(Iterable<String> cles) async {
    state = {...state, ...cles};
    await _persister();
  }

  Future<void> _persister() async {
    try {
      // Borné pour ne pas grossir indéfiniment.
      final liste = state.toList();
      final bornees = liste.length > 200
          ? liste.sublist(liste.length - 200)
          : liste;
      await ref.read(sharedPrefsProvider).setStringList(_cleLues, bornees);
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final notificationsLuesProvider =
    NotifierProvider<NotificationsLuesNotifier, Set<String>>(
      NotificationsLuesNotifier.new,
    );

/// Notifications générées depuis les données réelles du moment.
final notificationsProvider = Provider<List<NotificationLocale>>((ref) {
  final articles = ref.watch(tousArticlesProvider).value ?? const [];
  final reposts = ref.watch(repostsProvider);
  final ventes = ref.watch(ventesProvider).value ?? const [];
  final stats = ref.watch(statistiquesProvider).value;
  return genererNotifications(
    articles: [
      for (final a in articles)
        ArticleNotif(
          id: a.id,
          nom: a.nom,
          dateAchat: a.dateAchat,
          dateReference: dateReferenceDormance(a, reposts[a.id]),
          prixAchat: a.prixAchat,
          vendu: a.statut == StatutArticle.vendu.code,
        ),
    ],
    ventes: [
      for (final v in ventes)
        VenteNotif(
          plateforme: v.vente.plateforme,
          dateVente: v.vente.dateVente,
          prixReel: v.vente.prixReel,
          marge: v.margeReelle,
        ),
    ],
    objectifMensuel: ref.watch(objectifMensuelProvider),
    beneficeMois: stats?.beneficeMois ?? 0,
    maintenant: DateTime.now(),
    reglages: ref.watch(reglagesNotificationsProvider),
    dernierExportManuel: ref.watch(sauvegardeProtegeeProvider).dateExportManuel,
    aDesDonnees: articles.isNotEmpty,
    rappelSauvegardeMasqueLe: ref
        .watch(sauvegardeProtegeeProvider)
        .rappelMasqueLe,
    rappelsRepost: ref.watch(rappelsRepostProvider),
    campagnes: ref.watch(campagnesSoldesProvider),
  );
});

/// Nombre de notifications non lues (badge cloche).
final notificationsNonLuesProvider = Provider<int>((ref) {
  final lues = ref.watch(notificationsLuesProvider);
  return ref
      .watch(notificationsProvider)
      .where((n) => !lues.contains(n.cle))
      .length;
});
