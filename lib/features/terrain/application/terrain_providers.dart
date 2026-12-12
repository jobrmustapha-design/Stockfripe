import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/historique_prix.dart';
import '../domain/inventaire.dart';
import '../domain/recherche_globale.dart';

/// Session d'inventaire persistée (étape 21, V11) : on peut quitter
/// l'écran et reprendre le comptage plus tard. Sans stockage
/// (tests) : en mémoire seulement.
class SessionInventaireNotifier extends Notifier<SessionInventaire> {
  @override
  SessionInventaire build() {
    try {
      return decoderSessionInventaire(
        ref.read(sharedPrefsProvider).getString(cleSessionInventaire),
      );
    } catch (_) {
      return const SessionInventaire();
    }
  }

  Future<void> _persister() async {
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleSessionInventaire, encoderSessionInventaire(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  /// Coche/décoche un article présent.
  Future<void> basculer(int articleId) async {
    state = state.basculer(articleId);
    await _persister();
  }

  /// Termine la session (résumé des écarts) sans perdre les coches :
  /// elle reste reprenable tant qu'elle n'est pas réinitialisée.
  Future<void> terminer() async {
    state = state.copier(terminee: true);
    await _persister();
  }

  /// Reprend une session terminée.
  Future<void> reprendre() async {
    state = state.copier(terminee: false);
    await _persister();
  }

  /// Réinitialise complètement le comptage.
  Future<void> reinitialiser() async {
    state = const SessionInventaire();
    await _persister();
  }
}

final sessionInventaireProvider =
    NotifierProvider<SessionInventaireNotifier, SessionInventaire>(
      SessionInventaireNotifier.new,
    );

/// Requêtes récentes de la recherche globale, persistées localement.
class RecherchesRecentesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    try {
      return decoderRecherchesRecentes(
        ref.read(sharedPrefsProvider).getString(cleRecherchesRecentes),
      );
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persister() async {
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleRecherchesRecentes, encoderRecherchesRecentes(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  /// Mémorise une requête (max 5, doublons fusionnés).
  Future<void> memoriser(String requete) async {
    state = ajouterRequeteRecente(state, requete);
    await _persister();
  }

  /// Efface toutes les requêtes récentes.
  Future<void> effacer() async {
    state = const [];
    await _persister();
  }
}

final recherchesRecentesProvider =
    NotifierProvider<RecherchesRecentesNotifier, List<String>>(
      RecherchesRecentesNotifier.new,
    );

/// Historique des prix visés par article, persisté localement.
class HistoriquePrixNotifier extends Notifier<HistoriquePrix> {
  @override
  HistoriquePrix build() {
    try {
      return decoderHistoriquePrix(
        ref.read(sharedPrefsProvider).getString(cleHistoriquePrix),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Enregistre un changement de prix visé s'il a réellement changé.
  Future<void> enregistrer({
    required int articleId,
    required double? ancienPrix,
    required double? nouveauPrix,
    required SourceChangementPrix source,
  }) async {
    final nouvel = enregistrerChangementPrix(
      state,
      articleId: articleId,
      ancienPrix: ancienPrix,
      nouveauPrix: nouveauPrix,
      source: source,
    );
    if (identical(nouvel, state)) return;
    state = nouvel;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleHistoriquePrix, encoderHistoriquePrix(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final historiquePrixProvider =
    NotifierProvider<HistoriquePrixNotifier, HistoriquePrix>(
      HistoriquePrixNotifier.new,
    );
