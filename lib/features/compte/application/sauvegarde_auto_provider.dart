import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/providers.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/sauvegarde_auto.dart';
import 'compte_providers.dart';

/// Sauvegarde protégée (étape 17, V8) : copie automatique locale
/// datée du JSON de sauvegarde, régénérée au plus 1 fois par jour à
/// l'ouverture si des données existent, plus suivi du dernier export
/// manuel pour le rappel doux. Tout reste sur l'appareil.

/// État de la sauvegarde protégée.
class EtatSauvegardeProtegee {
  const EtatSauvegardeProtegee({
    this.dateAuto,
    this.dateExportManuel,
    this.rappelMasqueLe,
    this.aSauvegardeAuto = false,
  });

  final DateTime? dateAuto;
  final DateTime? dateExportManuel;
  final DateTime? rappelMasqueLe;
  final bool aSauvegardeAuto;

  EtatSauvegardeProtegee copie({
    DateTime? dateAuto,
    DateTime? dateExportManuel,
    DateTime? rappelMasqueLe,
    bool? aSauvegardeAuto,
  }) {
    return EtatSauvegardeProtegee(
      dateAuto: dateAuto ?? this.dateAuto,
      dateExportManuel: dateExportManuel ?? this.dateExportManuel,
      rappelMasqueLe: rappelMasqueLe ?? this.rappelMasqueLe,
      aSauvegardeAuto: aSauvegardeAuto ?? this.aSauvegardeAuto,
    );
  }
}

class SauvegardeProtegeeNotifier extends Notifier<EtatSauvegardeProtegee> {
  bool _assuranceEnCours = false;

  SharedPreferences? get _prefs {
    try {
      return ref.read(sharedPrefsProvider);
    } catch (_) {
      return null;
    }
  }

  @override
  EtatSauvegardeProtegee build() {
    final prefs = _prefs;
    if (prefs == null) return const EtatSauvegardeProtegee();
    return EtatSauvegardeProtegee(
      dateAuto: lireDateSauvegarde(prefs.getString(cleSauvegardeAutoDate)),
      dateExportManuel: lireDateSauvegarde(
        prefs.getString(cleDernierExportManuel),
      ),
      rappelMasqueLe: lireDateSauvegarde(
        prefs.getString(cleRappelExportMasque),
      ),
      aSauvegardeAuto:
          (prefs.getString(cleSauvegardeAutoJson) ?? '').isNotEmpty,
    );
  }

  /// À l'ouverture de l'app : régénère la sauvegarde automatique si
  /// elle date d'un jour précédent (ou n'existe pas) et que des
  /// données existent. Silencieux et sans effet sans stockage.
  Future<void> assurerSauvegardeAuto() async {
    if (_assuranceEnCours) return;
    final prefs = _prefs;
    if (prefs == null) return;
    _assuranceEnCours = true;
    try {
      final base = ref.read(baseDeDonneesProvider);
      final articles = await base.tousArticles();
      final maintenant = DateTime.now();
      if (!doitRegenererSauvegardeAuto(
        derniereAuto: state.dateAuto,
        maintenant: maintenant,
        aDesDonnees: articles.isNotEmpty,
      )) {
        return;
      }
      final json = await construireSauvegardeDepuis(
        base: base,
        profils: ref.read(profilsFraisProvider).value ?? profilsFraisDefaut,
        preferences: preferencesSauvegarde(prefs),
        etatLocal: etatLocalSauvegarde(prefs),
        maintenant: maintenant,
      );
      await prefs.setString(cleSauvegardeAutoJson, json);
      await prefs.setString(
        cleSauvegardeAutoDate,
        maintenant.toIso8601String(),
      );
      state = state.copie(dateAuto: maintenant, aSauvegardeAuto: true);
    } catch (_) {
      // Sauvegarde auto best-effort : ne jamais gêner l'ouverture.
    } finally {
      _assuranceEnCours = false;
    }
  }

  /// JSON de la sauvegarde automatique, ou null si aucune.
  String? lireSauvegardeAuto() {
    final json = _prefs?.getString(cleSauvegardeAutoJson);
    return (json == null || json.isEmpty) ? null : json;
  }

  /// Enregistre un export manuel (partage de la sauvegarde).
  Future<void> enregistrerExportManuel() async {
    final maintenant = DateTime.now();
    state = state.copie(dateExportManuel: maintenant);
    try {
      await _prefs?.setString(
        cleDernierExportManuel,
        maintenant.toIso8601String(),
      );
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  /// Masque le rappel d'export (il reviendra après 7 jours).
  Future<void> masquerRappel() async {
    final maintenant = DateTime.now();
    state = state.copie(rappelMasqueLe: maintenant);
    try {
      await _prefs?.setString(
        cleRappelExportMasque,
        maintenant.toIso8601String(),
      );
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final sauvegardeProtegeeProvider =
    NotifierProvider<SauvegardeProtegeeNotifier, EtatSauvegardeProtegee>(
      SauvegardeProtegeeNotifier.new,
    );
