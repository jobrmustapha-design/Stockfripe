import '../../../core/data/database.dart';

/// Bénéfice d'un mois donné (pour le graphique).
class BeneficeMensuel {
  const BeneficeMensuel({
    required this.annee,
    required this.mois,
    required this.montant,
  });

  final int annee;
  final int mois;
  final double montant;
}

/// Statistiques du tableau de bord, calculées à partir des ventes et
/// des articles (fonction pure, testée unitairement).
class Statistiques {
  const Statistiques({
    required this.beneficeMois,
    required this.beneficeAnnee,
    required this.chiffreAffairesAnnee,
    required this.nombreVendus,
    required this.delaiMoyenJours,
    required this.valeurStock,
    required this.beneficesParCategorie,
    required this.beneficesParMois,
  });

  /// Bénéfice (marges réelles) du mois en cours.
  final double beneficeMois;

  /// Bénéfice de l'année en cours.
  final double beneficeAnnee;

  /// Chiffre d'affaires de l'année en cours (somme des prix de vente).
  final double chiffreAffairesAnnee;

  /// Nombre total d'articles vendus.
  final int nombreVendus;

  /// Délai moyen entre achat et vente, en jours. Null sans vente.
  final double? delaiMoyenJours;

  /// Valeur d'achat du stock non vendu.
  final double valeurStock;

  /// Bénéfice par catégorie, trié décroissant.
  final List<MapEntry<String, double>> beneficesParCategorie;

  /// Bénéfices des 6 derniers mois, du plus ancien au plus récent.
  final List<BeneficeMensuel> beneficesParMois;
}

/// Calcule les statistiques du tableau de bord.
///
/// [maintenant] est injecté pour rendre les tests déterministes.
Statistiques calculerStatistiques(
  List<VenteAvecArticle> ventes,
  List<Article> articles,
  DateTime maintenant,
) {
  final mois = maintenant.month;
  final annee = maintenant.year;

  double beneficeMois = 0;
  double beneficeAnnee = 0;
  double chiffreAffairesAnnee = 0;
  final parCategorie = <String, double>{};

  for (final v in ventes) {
    final marge = v.margeReelle;
    final date = v.vente.dateVente;
    if (date.year == annee) {
      beneficeAnnee += marge;
      chiffreAffairesAnnee += v.vente.prixReel;
      if (date.month == mois) beneficeMois += marge;
    }
    parCategorie.update(
      v.article.categorie,
      (total) => total + marge,
      ifAbsent: () => marge,
    );
  }

  // Délai moyen de vente.
  final delaiMoyen = ventes.isEmpty
      ? null
      : ventes
                .map(
                  (v) =>
                      v.vente.dateVente.difference(v.article.dateAchat).inDays,
                )
                .reduce((a, b) => a + b) /
            ventes.length;

  // Valeur du stock non vendu (au prix d'achat).
  final valeurStock = articles
      .where((a) => a.statut != StatutArticle.vendu.code)
      .fold<double>(0, (total, a) => total + a.prixAchat);

  // Bénéfices des 6 derniers mois (mois courant inclus).
  final parMois = <BeneficeMensuel>[];
  for (var i = 5; i >= 0; i--) {
    final cible = DateTime(annee, mois - i);
    final total = ventes
        .where(
          (v) =>
              v.vente.dateVente.year == cible.year &&
              v.vente.dateVente.month == cible.month,
        )
        .fold<double>(0, (t, v) => t + v.margeReelle);
    parMois.add(
      BeneficeMensuel(annee: cible.year, mois: cible.month, montant: total),
    );
  }

  final categories = parCategorie.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return Statistiques(
    beneficeMois: beneficeMois,
    beneficeAnnee: beneficeAnnee,
    chiffreAffairesAnnee: chiffreAffairesAnnee,
    nombreVendus: ventes.length,
    delaiMoyenJours: delaiMoyen,
    valeurStock: valeurStock,
    beneficesParCategorie: categories,
    beneficesParMois: parMois,
  );
}
