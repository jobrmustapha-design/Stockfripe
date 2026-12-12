import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/providers.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/sauvegarde.dart';

/// Compte local (étape 12, V3) : profil de boutique 100 % sur
/// l'appareil. Aucun compte en ligne, aucun mot de passe, aucune
/// donnée envoyée — c'est le positionnement de StockFripe.

const cleNomBoutique = 'compte_nom_boutique';
const _cleStatutCotisations = 'cotisations_statut';
const _cleTauxCotisations = 'cotisations_taux';
const _cleObjectif = 'objectif_mensuel';
const _cleTheme = 'theme';

/// Nom de boutique / pseudo, persisté localement.
class NomBoutiqueNotifier extends Notifier<String> {
  @override
  String build() {
    try {
      return ref.read(sharedPrefsProvider).getString(cleNomBoutique) ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> choisir(String nom) async {
    state = nom.trim();
    try {
      await ref.read(sharedPrefsProvider).setString(cleNomBoutique, state);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final nomBoutiqueProvider =
    NotifierProvider<NomBoutiqueNotifier, String>(NomBoutiqueNotifier.new);

/// Initiales pour l'avatar : « Ma Fripe » → « MF », vide → « SF ».
String initialesBoutique(String nom) {
  final mots = nom.trim().split(RegExp(r'\s+'))
    ..removeWhere((m) => m.isEmpty);
  if (mots.isEmpty) return 'SF';
  if (mots.length == 1) {
    return mots.first.substring(0, 1).toUpperCase();
  }
  return (mots[0].substring(0, 1) + mots[1].substring(0, 1)).toUpperCase();
}

/// Construit la sauvegarde JSON complète des données actuelles.
Future<String> construireSauvegarde(WidgetRef ref) async {
  final base = ref.read(baseDeDonneesProvider);
  final articles = await base.tousArticles();
  final ventes = await base.toutesVentes();
  final profils =
      ref.read(profilsFraisProvider).value ?? profilsFraisDefaut;
  final preferences = <String, Object?>{};
  try {
    final prefs = ref.read(sharedPrefsProvider);
    for (final cle in [
      cleNomBoutique,
      _cleStatutCotisations,
      _cleTheme,
    ]) {
      final v = prefs.getString(cle);
      if (v != null) preferences[cle] = v;
    }
    for (final cle in [_cleTauxCotisations, _cleObjectif]) {
      final v = prefs.getDouble(cle);
      if (v != null) preferences[cle] = v;
    }
  } catch (_) {
    // Préférences indisponibles : sauvegarde des données métier seules.
  }
  return encoderSauvegarde(
    articles: articles,
    ventes: ventes,
    profilsFrais: profils,
    preferences: preferences,
    maintenant: DateTime.now(),
  );
}

/// Restaure une sauvegarde validée : remplace les données métier et
/// réapplique les préférences connues. À n'appeler qu'après
/// confirmation explicite. Retourne le résumé restauré.
Future<String> restaurerSauvegarde(WidgetRef ref, Sauvegarde sauvegarde) async {
  final base = ref.read(baseDeDonneesProvider);
  await base.restaurerSauvegarde(
    articlesRestaures: sauvegarde.articles,
    ventesRestaurees: sauvegarde.ventes,
    profilsRestaures: [
      for (final p in sauvegarde.profilsFrais)
        (
          plateforme: p.plateforme,
          pourcentage: p.pourcentage,
          fixe: p.fixe,
        ),
    ],
  );
  try {
    final prefs = ref.read(sharedPrefsProvider);
    for (final e in sauvegarde.preferences.entries) {
      final v = e.value;
      if (v is String) await prefs.setString(e.key, v);
      if (v is num) await prefs.setDouble(e.key, v.toDouble());
      if (v is bool) await prefs.setBool(e.key, v);
    }
  } catch (_) {
    // Préférences indisponibles : données métier restaurées quand même.
  }
  // Recharger les providers de préférences depuis le stockage.
  ref.invalidate(nomBoutiqueProvider);
  ref.invalidate(cotisationsProvider);
  ref.invalidate(objectifMensuelProvider);
  ref.invalidate(themeModeProvider);
  return sauvegarde.resume;
}

/// Efface toutes les données métier et le profil local.
/// À n'appeler qu'après double confirmation.
Future<void> effacerToutesDonnees(WidgetRef ref) async {
  await ref.read(baseDeDonneesProvider).toutEffacer();
  try {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.remove(cleNomBoutique);
  } catch (_) {
    // Rien à effacer côté préférences.
  }
  ref.invalidate(nomBoutiqueProvider);
}
