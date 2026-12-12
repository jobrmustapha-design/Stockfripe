import 'dart:convert';

import '../../../core/data/database.dart';
import '../../compte/domain/articles_boutique.dart';
import '../../compte/domain/boutiques.dart';

/// Objectifs mensuels par boutique (étape 27, V17) : un objectif
/// de bénéfice optionnel par profil boutique, suivi sur les ventes
/// du mois courant des articles rattachés à la boutique.
/// 100 % local, SharedPreferences (boutiqueId -> objectif €),
/// inclus dans la sauvegarde complète (liste blanche).
/// Organisation et motivation, pas un cloisonnement comptable :
/// l'objectif mensuel global reste inchangé. Logique pure testée.

/// Clé SharedPreferences des objectifs par boutique.
const cleObjectifsBoutique = 'objectifs_boutique_v1';

/// Objectifs boutiqueId -> objectif mensuel en € (> 0).
typedef ObjectifsBoutique = Map<String, double>;

/// Définit (ou retire si [objectif] ≤ 0) l'objectif d'une boutique.
ObjectifsBoutique definirObjectifBoutique(
  ObjectifsBoutique objectifs, {
  required String boutiqueId,
  required double objectif,
}) {
  if (objectif <= 0) {
    if (!objectifs.containsKey(boutiqueId)) return objectifs;
    return {...objectifs}..remove(boutiqueId);
  }
  final arrondi = (objectif * 100).round() / 100;
  if (objectifs[boutiqueId] == arrondi) return objectifs;
  return {...objectifs, boutiqueId: arrondi};
}

/// Bénéfice du mois de [maintenant] pour une boutique : marge
/// réelle des ventes du mois dont l'article est rattaché à la
/// boutique (boutique supprimée = articles « Sans boutique »,
/// jamais comptés ici).
double beneficeMoisBoutique({
  required List<VenteAvecArticle> ventes,
  required ArticlesBoutique mapping,
  required EtatBoutiques boutiques,
  required String boutiqueId,
  required DateTime maintenant,
}) {
  var total = 0.0;
  for (final vente in ventes) {
    final date = vente.vente.dateVente;
    if (date.year != maintenant.year || date.month != maintenant.month) {
      continue;
    }
    if (boutiqueDeArticle(mapping, vente.article.id, boutiques) != boutiqueId) {
      continue;
    }
    total += vente.margeReelle;
  }
  return total;
}

/// Progression d'un objectif de boutique sur le mois courant.
class ProgressionObjectifBoutique {
  const ProgressionObjectifBoutique({
    required this.realise,
    required this.objectif,
  });

  /// Bénéfice du mois déjà réalisé (peut être négatif).
  final double realise;

  /// Objectif mensuel (> 0).
  final double objectif;

  /// Part réalisée, bornée entre 0 et 1 pour la jauge.
  double get ratio => objectif <= 0 ? 0 : (realise / objectif).clamp(0.0, 1.0);

  /// Pourcentage réalisé (non borné, pour l'affichage).
  int get pourcentage => objectif <= 0 ? 0 : (realise / objectif * 100).round();

  bool get atteint => realise >= objectif;

  /// Reste à réaliser (0 si atteint).
  double get reste => atteint ? 0 : objectif - realise;
}

/// Progression de l'objectif d'une boutique, ou null si aucun
/// objectif n'est défini pour elle.
ProgressionObjectifBoutique? progressionObjectifBoutique({
  required ObjectifsBoutique objectifs,
  required String boutiqueId,
  required List<VenteAvecArticle> ventes,
  required ArticlesBoutique mapping,
  required EtatBoutiques boutiques,
  required DateTime maintenant,
}) {
  final objectif = objectifs[boutiqueId];
  if (objectif == null || objectif <= 0) return null;
  return ProgressionObjectifBoutique(
    realise: beneficeMoisBoutique(
      ventes: ventes,
      mapping: mapping,
      boutiques: boutiques,
      boutiqueId: boutiqueId,
      maintenant: maintenant,
    ),
    objectif: objectif,
  );
}

String encoderObjectifsBoutique(ObjectifsBoutique objectifs) =>
    jsonEncode(objectifs);

/// Lecture tolérante : entrées illisibles ou ≤ 0 ignorées.
ObjectifsBoutique decoderObjectifsBoutique(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final objectifs = <String, double>{};
    for (final e in decode.entries) {
      final valeur = e.value;
      if (e.key is String &&
          (e.key as String).isNotEmpty &&
          valeur is num &&
          valeur > 0) {
        objectifs[e.key as String] = valeur.toDouble();
      }
    }
    return objectifs;
  } catch (_) {
    return const {};
  }
}
