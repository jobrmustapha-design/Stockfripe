import '../../../core/data/database.dart';

/// Objectif de bénéfice annuel (étape 22, V12) : progression du
/// bénéfice net réel de l'année courante vers l'objectif choisi,
/// reste à faire et rythme mensuel nécessaire. Logique pure testée.
/// Objectif à 0 = désactivé.

/// Progression vers l'objectif annuel.
class ProgressionObjectifAnnuel {
  const ProgressionObjectifAnnuel({
    required this.objectif,
    required this.realiseNetReel,
    required this.moisRestants,
  });

  /// Objectif annuel en euros (0 = désactivé).
  final double objectif;

  /// Bénéfice net réel réalisé sur l'année courante (ventes −
  /// dépenses annexes), peut être négatif.
  final double realiseNetReel;

  /// Mois restants dans l'année, mois courant inclus (1 à 12).
  final int moisRestants;

  bool get actif => objectif > 0;

  /// Fraction réalisée bornée 0–1 pour la jauge (un réalisé
  /// négatif affiche une jauge vide, pas négative).
  double get fraction {
    if (!actif) return 0;
    final brute = realiseNetReel / objectif;
    if (brute < 0) return 0;
    if (brute > 1) return 1;
    return brute;
  }

  /// Pourcentage réalisé non borné (peut dépasser 100 %).
  double get pourcentage => actif ? realiseNetReel / objectif * 100 : 0;

  bool get atteint => actif && realiseNetReel >= objectif;

  /// Reste à faire pour atteindre l'objectif (0 si atteint).
  double get resteAFaire {
    if (!actif || atteint) return 0;
    return objectif - realiseNetReel;
  }

  /// Rythme net nécessaire par mois restant (mois courant inclus),
  /// 0 si objectif atteint ou désactivé.
  double get rythmeMensuelNecessaire =>
      resteAFaire == 0 ? 0 : resteAFaire / moisRestants;
}

/// Calcule la progression à la date [maintenant] à partir des
/// ventes et dépenses réelles de l'année courante.
ProgressionObjectifAnnuel progressionObjectifAnnuel({
  required double objectif,
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required DateTime maintenant,
}) {
  final annee = maintenant.year;
  final benefice = ventes
      .where((v) => v.vente.dateVente.year == annee)
      .fold<double>(0, (t, v) => t + v.margeReelle);
  final totalDepenses = depenses
      .where((d) => d.date.year == annee)
      .fold<double>(0, (t, d) => t + d.montant);
  return ProgressionObjectifAnnuel(
    objectif: objectif < 0 ? 0 : objectif,
    realiseNetReel: benefice - totalDepenses,
    moisRestants: 12 - maintenant.month + 1,
  );
}
