import '../../../core/data/database.dart';

/// Comparateur de périodes (étape 22, V12) : ce mois vs mois
/// précédent, cette année vs année précédente, à partir des ventes
/// et dépenses réelles. Logique pure testée, divisions par zéro
/// gérées honnêtement (pourcentage null, jamais d'infini affiché).

/// Totaux d'une période (mois ou année civile).
class TotauxPeriode {
  const TotauxPeriode({
    required this.chiffreAffaires,
    required this.benefice,
    required this.depenses,
    required this.nombreVentes,
  });

  final double chiffreAffaires;

  /// Marges réelles des ventes de la période.
  final double benefice;

  /// Dépenses annexes de la période.
  final double depenses;

  final int nombreVentes;

  /// Bénéfice net réel : bénéfice des ventes − dépenses.
  double get beneficeNetReel => benefice - depenses;

  /// Panier moyen (CA par vente), 0 sans vente.
  double get panierMoyen =>
      nombreVentes == 0 ? 0 : chiffreAffaires / nombreVentes;
}

/// Écart entre période courante et période de référence.
class EcartPeriode {
  const EcartPeriode({required this.ecart, required this.pourcentage});

  /// Différence en euros (ou en nombre pour les ventes).
  final double ecart;

  /// Variation en % de la référence, null si la référence est 0
  /// et la valeur courante non nulle (non calculable honnêtement).
  /// 0 si les deux sont à zéro.
  final double? pourcentage;

  bool get positif => ecart > 0;
  bool get negatif => ecart < 0;
  bool get stable => ecart == 0;
}

EcartPeriode _ecart(double courant, double reference) {
  final ecart = courant - reference;
  final double? pourcentage;
  if (reference == 0) {
    pourcentage = courant == 0 ? 0 : null;
  } else {
    pourcentage = ecart / reference.abs() * 100;
  }
  return EcartPeriode(ecart: ecart, pourcentage: pourcentage);
}

/// Comparaison d'une période à sa précédente, métrique par métrique.
class ComparaisonPeriode {
  const ComparaisonPeriode({required this.courante, required this.precedente});

  final TotauxPeriode courante;
  final TotauxPeriode precedente;

  EcartPeriode get ecartChiffreAffaires =>
      _ecart(courante.chiffreAffaires, precedente.chiffreAffaires);
  EcartPeriode get ecartBenefice =>
      _ecart(courante.benefice, precedente.benefice);
  EcartPeriode get ecartNetReel =>
      _ecart(courante.beneficeNetReel, precedente.beneficeNetReel);
  EcartPeriode get ecartVentes => _ecart(
    courante.nombreVentes.toDouble(),
    precedente.nombreVentes.toDouble(),
  );
  EcartPeriode get ecartPanierMoyen =>
      _ecart(courante.panierMoyen, precedente.panierMoyen);
}

/// Les deux comparaisons affichées au bilan.
class ComparaisonsPeriodes {
  const ComparaisonsPeriodes({required this.mois, required this.annee});

  /// Mois courant vs mois précédent.
  final ComparaisonPeriode mois;

  /// Année courante (en cours, partielle) vs année précédente.
  final ComparaisonPeriode annee;
}

TotauxPeriode _totaux(
  List<VenteAvecArticle> ventes,
  List<Depense> depenses,
  bool Function(DateTime date) dansPeriode,
) {
  var chiffreAffaires = 0.0;
  var benefice = 0.0;
  var nombreVentes = 0;
  for (final v in ventes) {
    if (!dansPeriode(v.vente.dateVente)) continue;
    chiffreAffaires += v.vente.prixReel;
    benefice += v.margeReelle;
    nombreVentes++;
  }
  final totalDepenses = depenses
      .where((d) => dansPeriode(d.date))
      .fold<double>(0, (t, d) => t + d.montant);
  return TotauxPeriode(
    chiffreAffaires: chiffreAffaires,
    benefice: benefice,
    depenses: totalDepenses,
    nombreVentes: nombreVentes,
  );
}

/// Calcule les comparaisons mois et année à la date [maintenant]
/// (injectée pour des tests déterministes). Le mois précédent de
/// janvier est décembre de l'année précédente.
ComparaisonsPeriodes calculerComparaisonsPeriodes({
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required DateTime maintenant,
}) {
  final moisPrecedent = DateTime(maintenant.year, maintenant.month - 1);
  bool memeMois(DateTime date, DateTime cible) =>
      date.year == cible.year && date.month == cible.month;

  return ComparaisonsPeriodes(
    mois: ComparaisonPeriode(
      courante: _totaux(ventes, depenses, (d) => memeMois(d, maintenant)),
      precedente: _totaux(ventes, depenses, (d) => memeMois(d, moisPrecedent)),
    ),
    annee: ComparaisonPeriode(
      courante: _totaux(ventes, depenses, (d) => d.year == maintenant.year),
      precedente: _totaux(
        ventes,
        depenses,
        (d) => d.year == maintenant.year - 1,
      ),
    ),
  );
}
