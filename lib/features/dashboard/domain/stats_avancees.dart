import '../../../core/data/database.dart';
import 'statistiques.dart';

/// Statistiques avancées du bilan (étape 14, V5) : rotation, marge
/// moyenne, tops catégories/plateformes, meilleur mois.
/// Calculs purs testés, sur tout l'historique (pas seulement l'année).

/// Une ligne de top (catégorie ou plateforme) par bénéfice.
class LigneTopStat {
  const LigneTopStat({
    required this.nom,
    required this.benefice,
    required this.nombreVentes,
  });

  final String nom;
  final double benefice;
  final int nombreVentes;
}

class StatistiquesAvancees {
  const StatistiquesAvancees({
    required this.tauxRotation,
    required this.delaiMoyenJours,
    required this.margeMoyenneParVente,
    required this.topCategories,
    required this.topPlateformes,
    required this.meilleurMois,
    required this.nombreVendus,
    required this.nombreArticles,
  });

  /// Part des articles vendus sur le total (0 à 1). 0 sans article.
  final double tauxRotation;

  /// Délai moyen achat -> vente en jours. Null sans vente.
  final double? delaiMoyenJours;

  /// Marge réelle moyenne par vente. Null sans vente.
  final double? margeMoyenneParVente;

  /// Top 3 catégories par bénéfice décroissant.
  final List<LigneTopStat> topCategories;

  /// Top 3 plateformes par bénéfice décroissant.
  final List<LigneTopStat> topPlateformes;

  /// Mois au bénéfice le plus élevé. Null sans vente.
  final BeneficeMensuel? meilleurMois;

  final int nombreVendus;
  final int nombreArticles;

  bool get aDesVentes => nombreVendus > 0;
}

StatistiquesAvancees calculerStatsAvancees(
  List<VenteAvecArticle> ventes,
  List<Article> articles,
) {
  final nombreArticles = articles.length;
  final vendus = articles
      .where((a) => a.statut == StatutArticle.vendu.code)
      .length;
  // La rotation se base sur les ventes réelles si la liste d'articles
  // est incomplète (filtre), sinon sur les statuts.
  final nombreVendus = ventes.length;
  final total = nombreArticles > nombreVendus ? nombreArticles : nombreVendus;
  final taux = total == 0
      ? 0.0
      : (vendus > nombreVendus ? vendus : nombreVendus) / total;

  final delaiMoyen = ventes.isEmpty
      ? null
      : ventes.map((v) => v.delaiVenteJours).reduce((a, b) => a + b) /
            ventes.length;
  final margeMoyenne = ventes.isEmpty
      ? null
      : ventes.fold<double>(0, (t, v) => t + v.margeReelle) / ventes.length;

  List<LigneTopStat> top(String Function(VenteAvecArticle) cle) {
    final parCle = <String, ({double benefice, int ventes})>{};
    for (final v in ventes) {
      final nom = cle(v).trim().isEmpty ? 'Non renseignée' : cle(v).trim();
      final actuel = parCle[nom] ?? (benefice: 0.0, ventes: 0);
      parCle[nom] = (
        benefice: actuel.benefice + v.margeReelle,
        ventes: actuel.ventes + 1,
      );
    }
    final lignes =
        [
          for (final e in parCle.entries)
            LigneTopStat(
              nom: e.key,
              benefice: e.value.benefice,
              nombreVentes: e.value.ventes,
            ),
        ]..sort((a, b) {
          final parBenefice = b.benefice.compareTo(a.benefice);
          return parBenefice != 0
              ? parBenefice
              : a.nom.toLowerCase().compareTo(b.nom.toLowerCase());
        });
    return lignes.take(3).toList();
  }

  BeneficeMensuel? meilleurMois;
  final parMois = <(int, int), double>{};
  for (final v in ventes) {
    final cle = (v.vente.dateVente.year, v.vente.dateVente.month);
    parMois[cle] = (parMois[cle] ?? 0) + v.margeReelle;
  }
  for (final e in parMois.entries) {
    if (meilleurMois == null || e.value > meilleurMois.montant) {
      meilleurMois = BeneficeMensuel(
        annee: e.key.$1,
        mois: e.key.$2,
        montant: e.value,
      );
    }
  }

  return StatistiquesAvancees(
    tauxRotation: taux.clamp(0, 1),
    delaiMoyenJours: delaiMoyen,
    margeMoyenneParVente: margeMoyenne,
    topCategories: top((v) => v.article.categorie),
    topPlateformes: top((v) => v.vente.plateforme),
    meilleurMois: meilleurMois,
    nombreVendus: nombreVendus,
    nombreArticles: nombreArticles,
  );
}
