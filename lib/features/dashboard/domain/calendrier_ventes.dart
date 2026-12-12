import '../../../core/data/database.dart';

/// Calendrier des ventes (étape 16, V7) : regroupement des ventes
/// par jour et par mois, grille mensuelle commençant le lundi.
/// Fonctions pures testées, aucun accès base.

/// Les ventes d'un jour donné, avec leurs totaux.
class JourVentes {
  const JourVentes({
    required this.date,
    required this.ventes,
    required this.chiffreAffaires,
    required this.benefice,
  });

  /// Jour (heure ramenée à minuit).
  final DateTime date;

  /// Ventes du jour, plus récentes d'abord.
  final List<VenteAvecArticle> ventes;

  final double chiffreAffaires;

  /// Somme des marges réelles du jour.
  final double benefice;

  int get nombreVentes => ventes.length;
}

/// Résumé d'un mois de ventes, jour par jour.
class MoisVentes {
  const MoisVentes({
    required this.annee,
    required this.mois,
    required this.parJour,
    required this.nombreVentes,
    required this.chiffreAffaires,
    required this.benefice,
    required this.meilleurJour,
  });

  final int annee;
  final int mois;

  /// Ventes regroupées par numéro de jour (1 à 31). Seuls les jours
  /// avec au moins une vente sont présents.
  final Map<int, JourVentes> parJour;

  final int nombreVentes;
  final double chiffreAffaires;
  final double benefice;

  /// Jour au bénéfice le plus élevé du mois. Null sans vente.
  /// En cas d'égalité, le jour le plus tôt gagne (déterministe).
  final JourVentes? meilleurJour;

  bool get aDesVentes => nombreVentes > 0;
}

/// Regroupe les ventes du mois [annee]/[mois] par jour.
MoisVentes calculerMoisVentes(
  List<VenteAvecArticle> ventes,
  int annee,
  int mois,
) {
  final parJourBrut = <int, List<VenteAvecArticle>>{};
  for (final v in ventes) {
    final d = v.vente.dateVente;
    if (d.year != annee || d.month != mois) continue;
    parJourBrut.putIfAbsent(d.day, () => []).add(v);
  }

  final parJour = <int, JourVentes>{};
  var nombre = 0;
  var ca = 0.0;
  var benefice = 0.0;
  JourVentes? meilleur;
  final jours = parJourBrut.keys.toList()..sort();
  for (final jour in jours) {
    final liste = parJourBrut[jour]!
      ..sort((a, b) => b.vente.dateVente.compareTo(a.vente.dateVente));
    final jourVentes = JourVentes(
      date: DateTime(annee, mois, jour),
      ventes: liste,
      chiffreAffaires: liste.fold<double>(0, (t, v) => t + v.vente.prixReel),
      benefice: liste.fold<double>(0, (t, v) => t + v.margeReelle),
    );
    parJour[jour] = jourVentes;
    nombre += jourVentes.nombreVentes;
    ca += jourVentes.chiffreAffaires;
    benefice += jourVentes.benefice;
    if (meilleur == null || jourVentes.benefice > meilleur.benefice) {
      meilleur = jourVentes;
    }
  }

  return MoisVentes(
    annee: annee,
    mois: mois,
    parJour: parJour,
    nombreVentes: nombre,
    chiffreAffaires: ca,
    benefice: benefice,
    meilleurJour: meilleur,
  );
}

/// Grille du mois : semaines de 7 cases commençant le lundi.
/// Les cases hors mois valent null (début/fin de grille).
List<List<DateTime?>> grilleMois(int annee, int mois) {
  final premier = DateTime(annee, mois, 1);
  final nombreJours = DateTime(annee, mois + 1, 0).day;
  // DateTime.weekday : lundi = 1 … dimanche = 7.
  final decalage = premier.weekday - 1;
  final cases = <DateTime?>[
    for (var i = 0; i < decalage; i++) null,
    for (var jour = 1; jour <= nombreJours; jour++) DateTime(annee, mois, jour),
  ];
  while (cases.length % 7 != 0) {
    cases.add(null);
  }
  return [for (var i = 0; i < cases.length; i += 7) cases.sublist(i, i + 7)];
}

/// Mois précédent (annee, mois), en gérant le changement d'année.
(int, int) moisPrecedent(int annee, int mois) =>
    mois == 1 ? (annee - 1, 12) : (annee, mois - 1);

/// Mois suivant (annee, mois), en gérant le changement d'année.
(int, int) moisSuivant(int annee, int mois) =>
    mois == 12 ? (annee + 1, 1) : (annee, mois + 1);

/// Peut-on avancer vers le mois suivant ? Jamais au-delà du mois
/// courant : le calendrier ne montre pas le futur.
bool peutAvancerMois(int annee, int mois, DateTime maintenant) {
  if (annee != maintenant.year) return annee < maintenant.year;
  return mois < maintenant.month;
}
