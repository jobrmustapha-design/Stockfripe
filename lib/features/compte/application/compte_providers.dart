import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../contacts/application/contacts_provider.dart';
import '../../depenses/application/depenses_boutique_provider.dart';
import '../../notifications/application/notifications_provider.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../partage/application/partage_providers.dart';
import '../../plateformes/application/plateformes_provider.dart';
import '../../reglages/application/couleur_accent_provider.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../reglages/application/taille_texte_provider.dart';
import '../../reglages/application/theme_prefs_provider.dart';
import '../../stock/application/rappels_repost_provider.dart';
import '../../stock/application/reposts_provider.dart';
import '../../terrain/application/terrain_providers.dart';
import '../domain/boutiques.dart';
import '../domain/sauvegarde.dart';
import '../domain/sauvegarde_auto.dart';
import 'articles_boutique_provider.dart';
import 'boutiques_provider.dart';

export '../domain/boutiques.dart' show cleNomBoutique;

/// Compte local (étape 12, V3) : profil de boutique 100 % sur
/// l'appareil. Aucun compte en ligne, aucun mot de passe, aucune
/// donnée envoyée — c'est le positionnement de StockFripe.
/// Depuis la V14 (étape 24), plusieurs profils boutiques coexistent
/// (voir boutiques.dart) ; le nom ci-dessous est celui de l'active.

const _cleStatutCotisations = 'cotisations_statut';
const _cleTauxCotisations = 'cotisations_taux';
const _cleObjectif = 'objectif_mensuel';
const _cleObjectifAnnuel = 'objectif_annuel';
const _cleTheme = 'theme';
const _cleAccent = 'couleur_accent';
const _cleTailleTexte = 'taille_texte';
const _cleNotificationsLues = 'notifications_lues_v1';

/// Nom de la boutique active (reçu, carte bilan, rapport PDF…).
/// Dérivé des profils boutiques ; le renommage passe par eux.
class NomBoutiqueNotifier extends Notifier<String> {
  @override
  String build() => ref.watch(boutiquesProvider).active.nom;

  Future<void> choisir(String nom) =>
      ref.read(boutiquesProvider.notifier).renommerActive(nom);
}

final nomBoutiqueProvider = NotifierProvider<NomBoutiqueNotifier, String>(
  NomBoutiqueNotifier.new,
);

/// Initiales pour l'avatar : « Ma Fripe » → « MF », vide → « SF ».
String initialesBoutique(String nom) {
  final mots = nom.trim().split(RegExp(r'\s+'))..removeWhere((m) => m.isEmpty);
  if (mots.isEmpty) return 'SF';
  if (mots.length == 1) {
    return mots.first.substring(0, 1).toUpperCase();
  }
  return (mots[0].substring(0, 1) + mots[1].substring(0, 1)).toUpperCase();
}

/// Préférences incluses dans la sauvegarde (valeurs JSON simples) :
/// boutique, cotisations, objectifs mensuel et annuel, thème,
/// couleur d'accent et taille du texte (V14).
Map<String, Object?> preferencesSauvegarde(SharedPreferences? prefs) {
  final preferences = <String, Object?>{};
  if (prefs == null) return preferences;
  for (final cle in [
    cleNomBoutique,
    _cleStatutCotisations,
    _cleTheme,
    _cleAccent,
    _cleTailleTexte,
  ]) {
    final v = prefs.getString(cle);
    if (v != null) preferences[cle] = v;
  }
  for (final cle in [_cleTauxCotisations, _cleObjectif, _cleObjectifAnnuel]) {
    final v = prefs.getDouble(cle);
    if (v != null) preferences[cle] = v;
  }
  return preferences;
}

/// État local complet inclus dans la sauvegarde v2 (V14) : reposts,
/// historique des prix, journal, inventaire, recherches récentes,
/// plateformes, notifications, boutiques. Les notifications lues
/// (liste côté prefs) sont sérialisées en JSON.
Map<String, String> etatLocalSauvegarde(SharedPreferences? prefs) {
  final etat = <String, String>{};
  if (prefs == null) return etat;
  for (final cle in clesEtatLocalSauvegarde) {
    if (cle == _cleNotificationsLues) {
      final lues = prefs.getStringList(cle);
      if (lues != null && lues.isNotEmpty) etat[cle] = jsonEncode(lues);
      continue;
    }
    final v = prefs.getString(cle);
    if (v != null && v.isNotEmpty) etat[cle] = v;
  }
  return etat;
}

/// Construit la sauvegarde JSON depuis la base et les profils
/// (partagé entre export manuel et sauvegarde automatique V8).
Future<String> construireSauvegardeDepuis({
  required BaseDeDonnees base,
  required List<ProfilFrais> profils,
  required Map<String, Object?> preferences,
  DateTime? maintenant,
  Map<String, String> etatLocal = const {},
}) async {
  final articles = await base.tousArticles();
  final ventes = await base.toutesVentes();
  final depenses = await base.toutesDepenses();
  return encoderSauvegarde(
    articles: articles,
    ventes: ventes,
    profilsFrais: profils,
    preferences: preferences,
    maintenant: maintenant ?? DateTime.now(),
    depenses: depenses,
    etatLocal: etatLocal,
  );
}

/// Construit la sauvegarde JSON complète des données actuelles.
Future<String> construireSauvegarde(WidgetRef ref) async {
  SharedPreferences? prefs;
  try {
    prefs = ref.read(sharedPrefsProvider);
  } catch (_) {
    // Préférences indisponibles : sauvegarde des données métier seules.
  }
  return construireSauvegardeDepuis(
    base: ref.read(baseDeDonneesProvider),
    profils: ref.read(profilsFraisProvider).value ?? profilsFraisDefaut,
    preferences: preferencesSauvegarde(prefs),
    etatLocal: etatLocalSauvegarde(prefs),
  );
}

/// Restaure une sauvegarde validée : remplace les données métier et
/// réapplique les préférences et l'état local connus (v2). À
/// n'appeler qu'après confirmation explicite. Retourne le résumé.
Future<String> restaurerSauvegarde(WidgetRef ref, Sauvegarde sauvegarde) async {
  final base = ref.read(baseDeDonneesProvider);
  await base.restaurerSauvegarde(
    articlesRestaures: sauvegarde.articles,
    ventesRestaurees: sauvegarde.ventes,
    profilsRestaures: [
      for (final p in sauvegarde.profilsFrais)
        (plateforme: p.plateforme, pourcentage: p.pourcentage, fixe: p.fixe),
    ],
    depensesRestaurees: sauvegarde.depenses,
  );
  try {
    final prefs = ref.read(sharedPrefsProvider);
    for (final e in sauvegarde.preferences.entries) {
      final v = e.value;
      if (v is String) await prefs.setString(e.key, v);
      if (v is num) await prefs.setDouble(e.key, v.toDouble());
      if (v is bool) await prefs.setBool(e.key, v);
    }
    // État local complet (v2) : clés en liste blanche uniquement
    // (filtrées dès le décodage). Une sauvegarde v1 n'en contient
    // pas : l'état local actuel est alors conservé tel quel.
    for (final e in sauvegarde.etatLocal.entries) {
      if (e.key == _cleNotificationsLues) {
        try {
          final decode = jsonDecode(e.value);
          if (decode is List) {
            await prefs.setStringList(e.key, [
              for (final v in decode)
                if (v is String) v,
            ]);
          }
        } catch (_) {
          // Lues illisibles : ignorées, le reste est restauré.
        }
        continue;
      }
      await prefs.setString(e.key, e.value);
    }
    // Cohérence boutiques : si la sauvegarde n'a pas de profils
    // (v1) mais un nom, la principale repart de ce nom.
    if (!sauvegarde.etatLocal.containsKey(cleBoutiques) &&
        sauvegarde.preferences[cleNomBoutique] is String) {
      await prefs.remove(cleBoutiques);
    }
  } catch (_) {
    // Préférences indisponibles : données métier restaurées quand même.
  }
  // Recharger les providers de préférences et d'état local.
  ref.invalidate(boutiquesProvider);
  ref.invalidate(nomBoutiqueProvider);
  ref.invalidate(cotisationsProvider);
  ref.invalidate(objectifMensuelProvider);
  ref.invalidate(objectifAnnuelProvider);
  ref.invalidate(themeModeProvider);
  ref.invalidate(couleurAccentProvider);
  ref.invalidate(tailleTexteProvider);
  ref.invalidate(repostsProvider);
  ref.invalidate(historiquePrixProvider);
  ref.invalidate(journalArticleProvider);
  ref.invalidate(sessionInventaireProvider);
  ref.invalidate(recherchesRecentesProvider);
  ref.invalidate(plateformesProvider);
  ref.invalidate(reglagesNotificationsProvider);
  ref.invalidate(notificationsLuesProvider);
  ref.invalidate(articlesBoutiqueProvider);
  ref.invalidate(rappelsRepostProvider);
  ref.invalidate(contactsProvider);
  ref.invalidate(liaisonsAcheteurProvider);
  ref.invalidate(liaisonsFournisseurProvider);
  ref.invalidate(depensesBoutiqueProvider);
  ref.invalidate(campagnesSoldesProvider);
  ref.invalidate(objectifsBoutiqueProvider);
  return sauvegarde.resume;
}

/// Efface toutes les données métier et le profil local.
/// À n'appeler qu'après double confirmation.
Future<void> effacerToutesDonnees(WidgetRef ref) async {
  await ref.read(baseDeDonneesProvider).toutEffacer();
  try {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.remove(cleNomBoutique);
    await prefs.remove(cleBoutiques);
    await prefs.remove('articles_boutique_v1');
    await prefs.remove('rappels_repost_v1');
    await prefs.remove('contacts_v1');
    await prefs.remove('ventes_acheteur_v1');
    await prefs.remove('articles_fournisseur_v1');
    await prefs.remove('depenses_boutique_v1');
    await prefs.remove('campagnes_soldes_v1');
    await prefs.remove('objectifs_boutique_v1');
    // La sauvegarde automatique part aussi : « tout effacer » ne doit
    // pas laisser une copie des données sur l'appareil (V8).
    await prefs.remove(cleSauvegardeAutoJson);
    await prefs.remove(cleSauvegardeAutoDate);
    await prefs.remove(cleDernierExportManuel);
    await prefs.remove(cleRappelExportMasque);
  } catch (_) {
    // Rien à effacer côté préférences.
  }
  ref.invalidate(boutiquesProvider);
  ref.invalidate(nomBoutiqueProvider);
  ref.invalidate(articlesBoutiqueProvider);
  ref.invalidate(rappelsRepostProvider);
  ref.invalidate(contactsProvider);
  ref.invalidate(liaisonsAcheteurProvider);
  ref.invalidate(liaisonsFournisseurProvider);
  ref.invalidate(depensesBoutiqueProvider);
  ref.invalidate(campagnesSoldesProvider);
  ref.invalidate(objectifsBoutiqueProvider);
}
