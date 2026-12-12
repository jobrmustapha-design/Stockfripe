import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/campagnes_soldes.dart';
import '../domain/objectifs_boutique.dart';

/// Promotions & objectifs (étape 27, V17), persistés en
/// SharedPreferences. Sans stockage (tests) : en mémoire seulement.
class CampagnesSoldesNotifier extends Notifier<List<CampagneSoldes>> {
  @override
  List<CampagneSoldes> build() {
    try {
      return decoderCampagnes(
        ref.read(sharedPrefsProvider).getString(cleCampagnesSoldes),
      );
    } catch (_) {
      return const [];
    }
  }

  Future<void> _enregistrer(List<CampagneSoldes> nouveau) async {
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleCampagnesSoldes, encoderCampagnes(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  /// Crée une campagne et retourne son id (null si invalide).
  Future<String?> creer({
    required String nom,
    required int pourcentage,
    required DateTime dateDebut,
    required DateTime dateFin,
    required Iterable<int> articleIds,
  }) async {
    final erreur = validerCampagne(
      nom: nom,
      pourcentage: pourcentage,
      dateDebut: dateDebut,
      dateFin: dateFin,
      articleIds: articleIds,
    );
    if (erreur != null) return null;
    final maintenant = DateTime.now();
    final id = 'campagne_${maintenant.microsecondsSinceEpoch}';
    await _enregistrer(
      ajouterCampagne(
        state,
        CampagneSoldes(
          id: id,
          nom: nom,
          pourcentage: pourcentage,
          dateDebut: dateDebut,
          dateFin: dateFin,
          articleIds: articleIds.toList(),
          creeLe: maintenant,
        ),
      ),
    );
    return id;
  }

  Future<void> supprimer(String id) =>
      _enregistrer(supprimerCampagne(state, id));
}

final campagnesSoldesProvider =
    NotifierProvider<CampagnesSoldesNotifier, List<CampagneSoldes>>(
      CampagnesSoldesNotifier.new,
    );

/// Objectifs mensuels par boutique (boutiqueId -> €).
class ObjectifsBoutiqueNotifier extends Notifier<ObjectifsBoutique> {
  @override
  ObjectifsBoutique build() {
    try {
      return decoderObjectifsBoutique(
        ref.read(sharedPrefsProvider).getString(cleObjectifsBoutique),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Définit l'objectif d'une boutique (≤ 0 = retirer).
  Future<void> definir(String boutiqueId, double objectif) async {
    final nouveau = definirObjectifBoutique(
      state,
      boutiqueId: boutiqueId,
      objectif: objectif,
    );
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleObjectifsBoutique, encoderObjectifsBoutique(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final objectifsBoutiqueProvider =
    NotifierProvider<ObjectifsBoutiqueNotifier, ObjectifsBoutique>(
      ObjectifsBoutiqueNotifier.new,
    );
