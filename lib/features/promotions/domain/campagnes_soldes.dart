import 'dart:convert';

/// Campagnes soldes (étape 27, V17) : une remise en % sur une
/// sélection d'articles actifs, pendant une fenêtre de dates
/// (jours inclusifs). Le prix promo est calculé à l'affichage —
/// le prix visé de l'article n'est jamais modifié, donc la fin de
/// campagne retire le badge automatiquement, sans rien à défaire.
/// 100 % local, SharedPreferences, aucune migration Drift ; les
/// campagnes voyagent dans la sauvegarde complète (liste blanche).
///
/// Chevauchements : un article peut appartenir à plusieurs
/// campagnes, mais une seule s'applique à la fois — la plus
/// récemment créée parmi les actives (« dernière gagne »).
/// Logique pure testée.

/// Clé SharedPreferences des campagnes soldes.
const cleCampagnesSoldes = 'campagnes_soldes_v1';

/// Remise maximale acceptée (%) : au-delà, ce n'est plus une solde.
const remiseMaxCampagne = 90;

/// Une campagne soldes locale.
class CampagneSoldes {
  const CampagneSoldes({
    required this.id,
    required this.nom,
    required this.pourcentage,
    required this.dateDebut,
    required this.dateFin,
    required this.articleIds,
    required this.creeLe,
  });

  final String id;
  final String nom;

  /// Remise en % (1 à [remiseMaxCampagne]).
  final int pourcentage;

  /// Premier jour de la campagne (inclus).
  final DateTime dateDebut;

  /// Dernier jour de la campagne (inclus).
  final DateTime dateFin;

  /// Articles concernés (ids, dédupliqués).
  final List<int> articleIds;

  /// Création : départage les chevauchements (dernière gagne).
  final DateTime creeLe;

  Map<String, Object?> versJson() => {
    'id': id,
    'nom': nom,
    'pourcentage': pourcentage,
    'dateDebut': dateDebut.toIso8601String(),
    'dateFin': dateFin.toIso8601String(),
    'articleIds': articleIds,
    'creeLe': creeLe.toIso8601String(),
  };

  static CampagneSoldes? depuisJson(Object? brut) {
    if (brut is! Map) return null;
    final id = brut['id'];
    final nom = brut['nom'];
    final pourcentage = brut['pourcentage'];
    final debut = DateTime.tryParse('${brut['dateDebut']}');
    final fin = DateTime.tryParse('${brut['dateFin']}');
    if (id is! String || id.isEmpty) return null;
    if (nom is! String || nom.trim().isEmpty) return null;
    if (pourcentage is! num) return null;
    final pct = pourcentage.toInt();
    if (pct < 1 || pct > remiseMaxCampagne) return null;
    if (debut == null || fin == null) return null;
    final ids = <int>[];
    final liste = brut['articleIds'];
    if (liste is List) {
      for (final e in liste) {
        if (e is num && e.toInt() > 0 && !ids.contains(e.toInt())) {
          ids.add(e.toInt());
        }
      }
    }
    return CampagneSoldes(
      id: id,
      nom: nom.trim(),
      pourcentage: pct,
      dateDebut: jourSeul(debut),
      dateFin: jourSeul(fin),
      articleIds: ids,
      creeLe: DateTime.tryParse('${brut['creeLe']}') ?? debut,
    );
  }
}

/// Ne garde que le jour (minuit local) : les fenêtres de campagne
/// se comparent au jour près, bornes incluses.
DateTime jourSeul(DateTime date) => DateTime(date.year, date.month, date.day);

/// État d'une campagne à une date donnée.
enum StatutCampagne {
  aVenir('À venir'),
  active('En cours'),
  terminee('Terminée');

  const StatutCampagne(this.libelle);
  final String libelle;
}

/// Statut de [campagne] le jour de [maintenant] (bornes incluses :
/// le jour de début et le jour de fin sont actifs).
StatutCampagne statutCampagne(CampagneSoldes campagne, DateTime maintenant) {
  final jour = jourSeul(maintenant);
  if (jour.isBefore(jourSeul(campagne.dateDebut))) {
    return StatutCampagne.aVenir;
  }
  if (jour.isAfter(jourSeul(campagne.dateFin))) {
    return StatutCampagne.terminee;
  }
  return StatutCampagne.active;
}

/// Prix promo d'un prix visé après remise, arrondi au centime,
/// jamais négatif. [pourcentage] est borné entre 0 et 100.
double prixPromo(double prixVise, int pourcentage) {
  final pct = pourcentage.clamp(0, 100);
  final promo = prixVise * (1 - pct / 100);
  final arrondi = (promo * 100).round() / 100;
  return arrondi < 0 ? 0 : arrondi;
}

/// Campagne active qui s'applique à un article le jour de
/// [maintenant], ou null. Chevauchement : la plus récemment créée
/// gagne (à création égale, la dernière de la liste).
CampagneSoldes? campagnePourArticle(
  List<CampagneSoldes> campagnes,
  int articleId,
  DateTime maintenant,
) {
  CampagneSoldes? gagnante;
  for (final campagne in campagnes) {
    if (!campagne.articleIds.contains(articleId)) continue;
    if (statutCampagne(campagne, maintenant) != StatutCampagne.active) {
      continue;
    }
    if (gagnante == null || !campagne.creeLe.isBefore(gagnante.creeLe)) {
      gagnante = campagne;
    }
  }
  return gagnante;
}

/// Prix promo applicable à un article (prix visé connu), ou null
/// si aucune campagne active ne le couvre.
double? prixPromoArticle(
  List<CampagneSoldes> campagnes,
  int articleId,
  double? prixVise,
  DateTime maintenant,
) {
  if (prixVise == null || prixVise <= 0) return null;
  final campagne = campagnePourArticle(campagnes, articleId, maintenant);
  if (campagne == null) return null;
  return prixPromo(prixVise, campagne.pourcentage);
}

/// Valide une campagne à créer ; retourne le message d'erreur en
/// français, ou null si tout va bien.
String? validerCampagne({
  required String nom,
  required int? pourcentage,
  required DateTime dateDebut,
  required DateTime dateFin,
  required Iterable<int> articleIds,
}) {
  if (nom.trim().isEmpty) return 'Donnez un nom à la campagne.';
  if (pourcentage == null ||
      pourcentage < 1 ||
      pourcentage > remiseMaxCampagne) {
    return 'Remise entre 1 % et $remiseMaxCampagne %.';
  }
  if (jourSeul(dateFin).isBefore(jourSeul(dateDebut))) {
    return 'La date de fin doit suivre la date de début.';
  }
  if (articleIds.isEmpty) {
    return 'Sélectionnez au moins un article.';
  }
  return null;
}

/// Ajoute une campagne (validée par [validerCampagne] côté UI ;
/// ici on déduplique les ids et on normalise les dates au jour).
List<CampagneSoldes> ajouterCampagne(
  List<CampagneSoldes> campagnes,
  CampagneSoldes campagne,
) {
  final ids = <int>[];
  for (final id in campagne.articleIds) {
    if (id > 0 && !ids.contains(id)) ids.add(id);
  }
  return [
    ...campagnes,
    CampagneSoldes(
      id: campagne.id,
      nom: campagne.nom.trim(),
      pourcentage: campagne.pourcentage,
      dateDebut: jourSeul(campagne.dateDebut),
      dateFin: jourSeul(campagne.dateFin),
      articleIds: ids,
      creeLe: campagne.creeLe,
    ),
  ];
}

/// Supprime une campagne par id (inconnue : liste inchangée).
List<CampagneSoldes> supprimerCampagne(
  List<CampagneSoldes> campagnes,
  String id,
) => [
  for (final c in campagnes)
    if (c.id != id) c,
];

/// Tri d'affichage : actives d'abord (fin la plus proche en tête),
/// puis à venir (début le plus proche), puis terminées (fin la
/// plus récente en tête).
List<CampagneSoldes> trierCampagnes(
  List<CampagneSoldes> campagnes,
  DateTime maintenant,
) {
  int rang(CampagneSoldes c) => switch (statutCampagne(c, maintenant)) {
    StatutCampagne.active => 0,
    StatutCampagne.aVenir => 1,
    StatutCampagne.terminee => 2,
  };
  final triees = [...campagnes];
  triees.sort((a, b) {
    final parRang = rang(a).compareTo(rang(b));
    if (parRang != 0) return parRang;
    return switch (statutCampagne(a, maintenant)) {
      StatutCampagne.active => a.dateFin.compareTo(b.dateFin),
      StatutCampagne.aVenir => a.dateDebut.compareTo(b.dateDebut),
      StatutCampagne.terminee => b.dateFin.compareTo(a.dateFin),
    };
  });
  return triees;
}

String encoderCampagnes(List<CampagneSoldes> campagnes) =>
    jsonEncode([for (final c in campagnes) c.versJson()]);

/// Lecture tolérante : entrées illisibles et doublons d'id écartés.
List<CampagneSoldes> decoderCampagnes(String? brut) {
  if (brut == null || brut.isEmpty) return const [];
  try {
    final decode = jsonDecode(brut);
    if (decode is! List) return const [];
    final campagnes = <CampagneSoldes>[];
    final ids = <String>{};
    for (final e in decode) {
      final campagne = CampagneSoldes.depuisJson(e);
      if (campagne != null && ids.add(campagne.id)) campagnes.add(campagne);
    }
    return campagnes;
  } catch (_) {
    return const [];
  }
}
