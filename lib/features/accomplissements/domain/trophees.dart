import '../../../core/data/database.dart';
import '../../stock/domain/lots.dart';

/// Trophées (étape 28, V18 « Version 3.0 — Accomplissements ») :
/// badges débloqués par des jalons réels, calculés depuis les
/// données locales du moment — aucun faux déblocage, rien n'est
/// stocké : si les données changent, les trophées suivent.
/// Logique pure testée.

/// Un trophée : jalon, valeur actuelle, cible et progression.
class Trophee {
  const Trophee({
    required this.id,
    required this.titre,
    required this.description,
    required this.icone,
    required this.valeur,
    required this.cible,
    required this.unite,
  });

  final String id;
  final String titre;
  final String description;

  /// Code d'icône (mappé côté UI, domaine sans Flutter).
  final String icone;

  /// Valeur actuelle mesurée dans les données.
  final double valeur;

  /// Seuil de déblocage.
  final double cible;

  /// Unité affichée (« ventes », « € », « jours », vide = oui/non).
  final String unite;

  bool get debloque => valeur >= cible;

  /// Progression 0 à 1 vers le déblocage.
  double get progression =>
      cible <= 0 ? 1 : (valeur / cible).clamp(0, 1).toDouble();

  /// Libellé de progression, ex. « 7 / 10 ventes ».
  String get libelleProgression {
    String nombre(double v) =>
        v == v.roundToDouble() ? '${v.toInt()}' : v.toStringAsFixed(0);
    final suffixe = unite.isEmpty ? '' : ' $unite';
    return '${nombre(valeur > cible ? cible : valeur)} / '
        '${nombre(cible)}$suffixe';
  }
}

String _jour(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// Lieu d'achat évoquant une brocante / un vide-grenier.
bool _lieuBrocante(String lieu) {
  final normalise = lieu.toLowerCase();
  return normalise.contains('brocante') ||
      normalise.contains('vide-grenier') ||
      normalise.contains('vide grenier');
}

/// Calcule tous les trophées depuis les données réelles.
///
/// [campagnesCreees] : nombre de campagnes soldes créées (toutes,
/// même terminées). [sessionBrocanteAvecAchats] : session brocante
/// en cours contenant au moins un achat. [inventaireSansEcart] :
/// dernier inventaire terminé avec tous les articles actifs trouvés.
List<Trophee> calculerTrophees({
  required List<Article> articles,
  required List<VenteAvecArticle> ventes,
  required int campagnesCreees,
  required double objectifMensuel,
  bool sessionBrocanteAvecAchats = false,
  bool inventaireSansEcart = false,
}) {
  final nbVentes = ventes.length.toDouble();
  final beneficeCumule = ventes.fold<double>(0, (t, v) => t + v.margeReelle);
  final aLot = articles.any((a) => nomLotDepuisLieu(a.lieuAchat) != null);
  final aBrocante =
      sessionBrocanteAvecAchats ||
      articles.any((a) => _lieuBrocante(a.lieuAchat));

  // Objectif mensuel atteint au moins un mois (bénéfice du mois).
  var objectifAtteint = false;
  if (objectifMensuel > 0) {
    final parMois = <String, double>{};
    for (final v in ventes) {
      final cle = '${v.vente.dateVente.year}-${v.vente.dateVente.month}';
      parMois[cle] = (parMois[cle] ?? 0) + v.margeReelle;
    }
    objectifAtteint = parMois.values.any((b) => b >= objectifMensuel);
  }

  // Jours d'activité distincts : ajouts d'articles + ventes.
  final jours = <String>{
    for (final a in articles) _jour(a.creeLe),
    for (final v in ventes) _jour(v.vente.dateVente),
  };

  Trophee ventesTrophee(String id, String titre, double cible) => Trophee(
    id: id,
    titre: titre,
    description: cible == 1
        ? 'Réaliser votre première vente'
        : 'Atteindre $cible ventes au total',
    icone: 'vente',
    valeur: nbVentes,
    cible: cible,
    unite: 'ventes',
  );
  Trophee beneficeTrophee(String id, double cible) => Trophee(
    id: id,
    titre: '${cible.toInt()} € de bénéfice',
    description: 'Cumuler ${cible.toInt()} € de bénéfice sur vos ventes',
    icone: 'benefice',
    valeur: beneficeCumule < 0 ? 0 : beneficeCumule,
    cible: cible,
    unite: '€',
  );
  Trophee ouiNon(
    String id,
    String titre,
    String description,
    String icone,
    bool fait,
  ) => Trophee(
    id: id,
    titre: titre,
    description: description,
    icone: icone,
    valeur: fait ? 1 : 0,
    cible: 1,
    unite: '',
  );

  return [
    ouiNon(
      'premier_article',
      'Premier article',
      'Ajouter votre premier article au stock',
      'article',
      articles.isNotEmpty,
    ),
    ventesTrophee('premiere_vente', 'Première vente', 1),
    ventesTrophee('ventes_10', '10 ventes', 10),
    ventesTrophee('ventes_50', '50 ventes', 50),
    ventesTrophee('ventes_100', '100 ventes', 100),
    beneficeTrophee('benefice_100', 100),
    beneficeTrophee('benefice_500', 500),
    beneficeTrophee('benefice_1000', 1000),
    ouiNon(
      'premier_lot',
      'Premier lot',
      'Acheter votre premier lot d’articles',
      'lot',
      aLot,
    ),
    ouiNon(
      'premiere_brocante',
      'Première brocante',
      'Acheter en brocante ou vide-grenier',
      'brocante',
      aBrocante,
    ),
    ouiNon(
      'objectif_atteint',
      'Objectif atteint',
      'Atteindre votre objectif mensuel de bénéfice',
      'objectif',
      objectifAtteint,
    ),
    Trophee(
      id: 'activite_30_jours',
      titre: '30 jours d’activité',
      description: 'Utiliser StockFripe sur 30 jours différents',
      icone: 'calendrier',
      valeur: jours.length.toDouble(),
      cible: 30,
      unite: 'jours',
    ),
    ouiNon(
      'premiere_campagne',
      'Première campagne soldes',
      'Créer votre première campagne de soldes',
      'soldes',
      campagnesCreees > 0,
    ),
    ouiNon(
      'inventaire_parfait',
      'Inventaire parfait',
      'Terminer un inventaire sans aucun écart',
      'inventaire',
      inventaireSansEcart,
    ),
  ];
}

/// Trophées débloqués, dans l'ordre de la liste.
List<Trophee> tropheesDebloques(List<Trophee> trophees) => [
  for (final t in trophees)
    if (t.debloque) t,
];

/// Prochain trophée à viser : le non débloqué le plus proche de sa
/// cible (progression la plus haute, premier en cas d'égalité).
/// Null si tout est débloqué.
Trophee? prochainTrophee(List<Trophee> trophees) {
  Trophee? meilleur;
  for (final t in trophees) {
    if (t.debloque) continue;
    if (meilleur == null || t.progression > meilleur.progression) {
      meilleur = t;
    }
  }
  return meilleur;
}
