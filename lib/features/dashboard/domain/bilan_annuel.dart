import 'package:intl/intl.dart';

import '../../../core/data/database.dart';
import 'rentabilite_sources.dart';
import 'statistiques.dart';

/// Bilan annuel « Mon année » (étape 20, V10) : agrégations d'une
/// année civile à partir des ventes et dépenses réelles.
/// Logique pure testée.

/// Synthèse d'une année civile.
class BilanAnnuel {
  const BilanAnnuel({
    required this.annee,
    required this.chiffreAffaires,
    required this.benefice,
    required this.depenses,
    required this.articlesVendus,
    required this.meilleureCategorie,
    required this.meilleurePlateforme,
    required this.meilleureSource,
    required this.meilleurMois,
    required this.beneficesParMois,
  });

  final int annee;

  /// Somme des prix de vente de l'année.
  final double chiffreAffaires;

  /// Somme des marges réelles de l'année.
  final double benefice;

  /// Dépenses annexes de l'année.
  final double depenses;

  /// Bénéfice net réel : bénéfice des ventes − dépenses.
  double get beneficeNetReel => benefice - depenses;

  final int articlesVendus;

  /// (nom, bénéfice) ou null si aucune vente.
  final MapEntry<String, double>? meilleureCategorie;
  final MapEntry<String, double>? meilleurePlateforme;
  final MapEntry<String, double>? meilleureSource;

  /// Mois au bénéfice maximal (1-12), null sans vente.
  final int? meilleurMois;

  /// Bénéfice de chaque mois, janvier → décembre (12 valeurs).
  final List<BeneficeMensuel> beneficesParMois;

  bool get estVide => articlesVendus == 0 && depenses == 0;
}

/// Années présentes dans les données (ventes ou dépenses), de la
/// plus récente à la plus ancienne. Toujours au moins [anneeCourante].
List<int> anneesDisponibles({
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required int anneeCourante,
}) {
  final annees = <int>{
    anneeCourante,
    for (final v in ventes) v.vente.dateVente.year,
    for (final d in depenses) d.date.year,
  }.toList()..sort((a, b) => b.compareTo(a));
  return annees;
}

MapEntry<String, double>? _meilleur(Map<String, double> totaux) {
  MapEntry<String, double>? meilleur;
  for (final e in totaux.entries) {
    if (meilleur == null ||
        e.value > meilleur.value ||
        (e.value == meilleur.value && e.key.compareTo(meilleur.key) < 0)) {
      meilleur = e;
    }
  }
  return meilleur;
}

/// Calcule le bilan d'une année civile.
BilanAnnuel calculerBilanAnnuel({
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required int annee,
}) {
  var chiffreAffaires = 0.0;
  var benefice = 0.0;
  var articlesVendus = 0;
  final parCategorie = <String, double>{};
  final parPlateforme = <String, double>{};
  final parSource = <String, double>{};
  final parMois = List<double>.filled(12, 0);
  final ventesParMois = List<int>.filled(12, 0);

  for (final v in ventes) {
    final date = v.vente.dateVente;
    if (date.year != annee) continue;
    final marge = v.margeReelle;
    chiffreAffaires += v.vente.prixReel;
    benefice += marge;
    articlesVendus++;
    parMois[date.month - 1] += marge;
    ventesParMois[date.month - 1]++;
    parCategorie.update(
      v.article.categorie,
      (t) => t + marge,
      ifAbsent: () => marge,
    );
    final plateforme = v.vente.plateforme.trim().isEmpty
        ? 'Non précisée'
        : v.vente.plateforme.trim();
    parPlateforme.update(plateforme, (t) => t + marge, ifAbsent: () => marge);
    final source = sourceDepuisLieu(v.article.lieuAchat);
    parSource.update(source, (t) => t + marge, ifAbsent: () => marge);
  }

  final totalDepenses = depenses
      .where((d) => d.date.year == annee)
      .fold<double>(0, (t, d) => t + d.montant);

  int? meilleurMois;
  if (articlesVendus > 0) {
    var meilleur = double.negativeInfinity;
    for (var m = 0; m < 12; m++) {
      if (ventesParMois[m] > 0 && parMois[m] > meilleur) {
        meilleur = parMois[m];
        meilleurMois = m + 1;
      }
    }
  }

  return BilanAnnuel(
    annee: annee,
    chiffreAffaires: chiffreAffaires,
    benefice: benefice,
    depenses: totalDepenses,
    articlesVendus: articlesVendus,
    meilleureCategorie: _meilleur(parCategorie),
    meilleurePlateforme: _meilleur(parPlateforme),
    meilleureSource: _meilleur(parSource),
    meilleurMois: meilleurMois,
    beneficesParMois: [
      for (var m = 0; m < 12; m++)
        BeneficeMensuel(annee: annee, mois: m + 1, montant: parMois[m]),
    ],
  );
}

/// Texte partageable du bilan annuel.
String texteBilanAnnuel(BilanAnnuel bilan) {
  final euros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
  const nomsMois = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
  final lignes = <String>[
    'StockFripe — Mon année ${bilan.annee}',
    '',
    'Articles vendus : ${bilan.articlesVendus}',
    'Chiffre d’affaires : ${euros.format(bilan.chiffreAffaires)}',
    'Bénéfice des ventes : ${euros.format(bilan.benefice)}',
    if (bilan.depenses > 0)
      'Dépenses annexes : −${euros.format(bilan.depenses)}',
    'Bénéfice net réel : ${euros.format(bilan.beneficeNetReel)}',
    if (bilan.meilleurMois != null)
      'Meilleur mois : ${nomsMois[bilan.meilleurMois! - 1]}',
    if (bilan.meilleureCategorie != null)
      'Meilleure catégorie : ${bilan.meilleureCategorie!.key} '
          '(${euros.format(bilan.meilleureCategorie!.value)})',
    if (bilan.meilleurePlateforme != null)
      'Meilleure plateforme : ${bilan.meilleurePlateforme!.key} '
          '(${euros.format(bilan.meilleurePlateforme!.value)})',
    if (bilan.meilleureSource != null)
      'Meilleure source d’achat : ${bilan.meilleureSource!.key} '
          '(${euros.format(bilan.meilleureSource!.value)})',
  ];
  return lignes.join('\n');
}
