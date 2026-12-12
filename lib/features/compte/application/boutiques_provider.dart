import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/boutiques.dart';

/// Profils boutiques locaux (étape 24, V14). Migration douce : sans
/// `boutiques_v1`, la boutique principale reprend l'ancien nom unique
/// (`compte_nom_boutique`), qui reste synchronisé avec le nom de la
/// boutique active pour le reçu, la carte bilan et le rapport PDF.
/// Sans stockage (tests) : en mémoire seulement.
class BoutiquesNotifier extends Notifier<EtatBoutiques> {
  @override
  EtatBoutiques build() {
    try {
      final prefs = ref.read(sharedPrefsProvider);
      return decoderBoutiques(prefs.getString(cleBoutiques)) ??
          EtatBoutiques.depuisNomExistant(prefs.getString(cleNomBoutique));
    } catch (_) {
      return EtatBoutiques.depuisNomExistant(null);
    }
  }

  Future<void> _persister() async {
    try {
      final prefs = ref.read(sharedPrefsProvider);
      await prefs.setString(cleBoutiques, encoderBoutiques(state));
      // Synchronisation historique : nom de l'active.
      await prefs.setString(cleNomBoutique, state.active.nom);
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  Future<void> ajouter({
    required String nom,
    String ville = '',
    int? couleur,
  }) async {
    state = state.ajouter(
      nom: nom,
      ville: ville,
      couleur: couleur,
      nouvelId: 'b${DateTime.now().microsecondsSinceEpoch}',
    );
    await _persister();
  }

  Future<void> modifier(
    String id, {
    String? nom,
    String? ville,
    int? couleur,
  }) async {
    state = state.modifier(id, nom: nom, ville: ville, couleur: couleur);
    await _persister();
  }

  Future<void> renommerActive(String nom) async {
    state = state.renommerActive(nom);
    await _persister();
  }

  Future<void> activer(String id) async {
    state = state.activer(id);
    await _persister();
  }

  Future<void> supprimer(String id) async {
    state = state.supprimer(id);
    await _persister();
  }
}

final boutiquesProvider = NotifierProvider<BoutiquesNotifier, EtatBoutiques>(
  BoutiquesNotifier.new,
);
