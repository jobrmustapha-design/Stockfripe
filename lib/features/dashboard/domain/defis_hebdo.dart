import '../../../core/data/database.dart';
import 'bilan_pro.dart';

/// Défis hebdomadaires (étape 16, V7) : 3 défis renouvelés chaque
/// semaine, sélectionnés de façon déterministe selon la semaine ISO
/// et adaptés aux données réelles. La progression est dérivée des
/// données de la semaine en cours (lundi à dimanche) : rien n'est
/// stocké, rien ne peut être coché à la main. Logique pure testée.

/// Lundi 00 h 00 de la semaine contenant [date].
DateTime debutSemaine(DateTime date) {
  final jour = DateTime(date.year, date.month, date.day);
  return jour.subtract(Duration(days: jour.weekday - 1));
}

/// Numéro de semaine ISO 8601 et année ISO associée.
/// (La semaine 1 est celle qui contient le premier jeudi de l'année.)
(int, int) semaineIso(DateTime date) {
  final jour = DateTime(date.year, date.month, date.day);
  // Jeudi de la semaine courante : il fixe l'année ISO.
  final jeudi = jour.add(Duration(days: 4 - jour.weekday));
  final anneeIso = jeudi.year;
  final premierJanvier = DateTime(anneeIso, 1, 1);
  // Premier jeudi de l'année ISO.
  final premierJeudi = premierJanvier.add(
    Duration(days: (4 - premierJanvier.weekday + 7) % 7),
  );
  final semaine = 1 + jeudi.difference(premierJeudi).inDays ~/ 7;
  return (anneeIso, semaine);
}

/// Clé stable de la semaine, ex. « 2026-S50 ».
String cleSemaine(DateTime date) {
  final (annee, semaine) = semaineIso(date);
  return '$annee-S${semaine.toString().padLeft(2, '0')}';
}

/// Types de défis proposés.
enum TypeDefi { ventes, dormants, ajouts, benefice }

/// Un défi de la semaine, avec sa progression réelle.
class DefiHebdo {
  const DefiHebdo({
    required this.type,
    required this.titre,
    required this.description,
    required this.cible,
    required this.valeurActuelle,
    required this.unite,
  });

  final TypeDefi type;
  final String titre;
  final String description;

  /// Objectif à atteindre (> 0).
  final double cible;

  /// Progression réelle de la semaine (peut dépasser la cible).
  final double valeurActuelle;

  /// Unité affichée : « ventes », « articles », « € »…
  final String unite;

  /// Progression bornée 0 à 1 pour la jauge.
  double get progression =>
      cible <= 0 ? 1 : (valeurActuelle / cible).clamp(0.0, 1.0);

  bool get reussi => valeurActuelle >= cible;
}

bool _dansSemaine(DateTime date, DateTime debut) {
  final fin = debut.add(const Duration(days: 7));
  return !date.isBefore(debut) && date.isBefore(fin);
}

/// Génère les 3 défis de la semaine de [maintenant].
///
/// Sélection déterministe : l'ordre des types tourne selon le numéro
/// de semaine ISO, donc les défis changent d'une semaine à l'autre
/// mais restent identiques toute la semaine (et d'un appareil à
/// l'autre, à données égales). Le défi dormants n'est proposé que
/// s'il existe des articles dormants à reposter ; il est alors
/// remplacé par le type suivant de la rotation.
List<DefiHebdo> genererDefisSemaine({
  required List<VenteAvecArticle> ventes,
  required List<Article> articles,
  required DateTime maintenant,
  Map<int, DateTime> reposts = const {},
}) {
  final debut = debutSemaine(maintenant);
  final (_, semaine) = semaineIso(maintenant);

  // --- Progression réelle de la semaine ---
  final ventesSemaine = ventes
      .where((v) => _dansSemaine(v.vente.dateVente, debut))
      .toList();
  final beneficeSemaine = ventesSemaine.fold<double>(
    0,
    (t, v) => t + v.margeReelle,
  );
  final ajoutsSemaine = articles
      .where((a) => _dansSemaine(a.creeLe, debut))
      .length;
  final repostsSemaine = reposts.values
      .where((d) => _dansSemaine(d, debut))
      .length;
  final dormants = stockDormant(
    articles,
    maintenant,
    reposts: reposts,
  ).articles.length;

  // --- Cibles adaptées au rythme récent (4 dernières semaines) ---
  final debutFenetre = maintenant.subtract(const Duration(days: 28));
  final ventesRecentes = ventes
      .where(
        (v) =>
            v.vente.dateVente.isAfter(debutFenetre) &&
            !v.vente.dateVente.isAfter(maintenant),
      )
      .toList();
  final rythmeVentes = ventesRecentes.length / 4;
  final cibleVentes = (rythmeVentes.ceil() + 1).clamp(2, 10).toDouble();
  final beneficeRecent =
      ventesRecentes.fold<double>(0, (t, v) => t + v.margeReelle) / 4;
  // Cible bénéfice : rythme hebdo + 20 %, arrondie à la dizaine,
  // plancher 20 €, plafond 500 €.
  final cibleBenefice =
      ((beneficeRecent * 1.2) / 10).ceil().clamp(2, 50) * 10.0;
  final cibleAjouts = articles.length < 20 ? 5.0 : 3.0;
  final cibleDormants = dormants.clamp(1, 3).toDouble();

  DefiHebdo construire(TypeDefi type) => switch (type) {
    TypeDefi.ventes => DefiHebdo(
      type: type,
      titre: 'Vendre ${cibleVentes.round()} article(s)',
      description:
          'Au rythme récent, un petit effort de plus '
          'cette semaine.',
      cible: cibleVentes,
      valeurActuelle: ventesSemaine.length.toDouble(),
      unite: 'ventes',
    ),
    TypeDefi.dormants => DefiHebdo(
      type: type,
      titre: 'Reposter ${cibleDormants.round()} dormant(s)',
      description:
          '$dormants article(s) dorment depuis plus de '
          '30 jours : un repost relance leur visibilité.',
      cible: cibleDormants,
      valeurActuelle: repostsSemaine.toDouble(),
      unite: 'reposts',
    ),
    TypeDefi.ajouts => DefiHebdo(
      type: type,
      titre: 'Ajouter ${cibleAjouts.round()} article(s)',
      description:
          'Sourcing de la semaine : brocante, lot ou '
          'vide-grenier, alimentez le stock.',
      cible: cibleAjouts,
      valeurActuelle: ajoutsSemaine.toDouble(),
      unite: 'articles',
    ),
    TypeDefi.benefice => DefiHebdo(
      type: type,
      titre: 'Atteindre ${cibleBenefice.round()} € de bénéfice',
      description:
          'Bénéfice des ventes de la semaine, marges '
          'réelles uniquement.',
      cible: cibleBenefice,
      valeurActuelle: beneficeSemaine,
      unite: '€',
    ),
  };

  // Rotation déterministe selon la semaine ISO.
  final types = TypeDefi.values;
  final depart = semaine % types.length;
  final ordre = [
    for (var i = 0; i < types.length; i++) types[(depart + i) % types.length],
  ];
  final choisis = <TypeDefi>[];
  for (final type in ordre) {
    if (choisis.length >= 3) break;
    if (type == TypeDefi.dormants && dormants == 0) continue;
    choisis.add(type);
  }
  // Filet de sécurité : toujours 3 défis (dormants exclu si aucun).
  for (final type in ordre) {
    if (choisis.length >= 3) break;
    if (!choisis.contains(type) && type != TypeDefi.dormants) {
      choisis.add(type);
    }
  }
  return [for (final type in choisis) construire(type)];
}
