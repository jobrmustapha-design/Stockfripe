import '../../../core/data/database.dart';
import '../../stock/domain/lots.dart';

/// Rentabilité par source d'achat (étape 19, V9) : où vaut-il le
/// mieux acheter ? Regroupement des articles par lieu d'achat, avec
/// bénéfice réalisé et taux de vente. Logique pure testée.

/// Libellé de la source quand aucun lieu n'est renseigné.
const sourceSansLieu = 'Sans lieu précisé';

/// Source d'achat déduite du champ `lieuAchat` d'un article.
///
/// - Lot avec lieu (« Lot : nom — Brocante de Lille ») : le lieu du lot.
/// - Lot sans lieu (« Lot : nom ») : le libellé du lot.
/// - Sinon : le lieu saisi, ou [sourceSansLieu] s'il est vide.
String sourceDepuisLieu(String lieuAchat) {
  final valeur = lieuAchat.trim();
  if (valeur.startsWith(prefixeLot)) {
    final reste = valeur.substring(prefixeLot.length).trim();
    final morceaux = reste.split(' — ');
    if (morceaux.length > 1 && morceaux.last.trim().isNotEmpty) {
      return morceaux.last.trim();
    }
    return reste.isEmpty ? sourceSansLieu : '$prefixeLot$reste';
  }
  return valeur.isEmpty ? sourceSansLieu : valeur;
}

/// Rentabilité d'une source d'achat.
class RentabiliteSource {
  const RentabiliteSource({
    required this.source,
    required this.articlesAchetes,
    required this.articlesVendus,
    required this.capitalInvesti,
    required this.beneficeRealise,
  });

  final String source;
  final int articlesAchetes;
  final int articlesVendus;

  /// Somme des prix d'achat de tous les articles de la source.
  final double capitalInvesti;

  /// Somme des marges réelles des articles vendus de la source.
  final double beneficeRealise;

  /// Part des articles achetés déjà vendus (0 à 1).
  double get tauxVente =>
      articlesAchetes == 0 ? 0 : articlesVendus / articlesAchetes;

  /// Retour sur capital investi (bénéfice / capital), null si aucun
  /// capital (articles gratuits).
  double? get retourSurCapital =>
      capitalInvesti <= 0 ? null : beneficeRealise / capitalInvesti;
}

/// Calcule la rentabilité par source, triée par bénéfice réalisé
/// décroissant (puis vendus décroissants, puis nom), limitée aux
/// [limite] meilleures. Les sources sans aucun article sont absentes.
List<RentabiliteSource> calculerRentabiliteSources(
  List<Article> articles,
  List<VenteAvecArticle> ventes, {
  int limite = 5,
}) {
  final margeParArticle = <int, double>{
    for (final v in ventes) v.article.id: v.margeReelle,
  };
  final parSource = <String, _AccumulateurSource>{};
  for (final article in articles) {
    final source = sourceDepuisLieu(article.lieuAchat);
    final acc = parSource.putIfAbsent(source, _AccumulateurSource.new);
    acc.achetes++;
    acc.capital += article.prixAchat;
    final marge = margeParArticle[article.id];
    if (marge != null) {
      acc.vendus++;
      acc.benefice += marge;
    }
  }
  final sources =
      [
        for (final e in parSource.entries)
          RentabiliteSource(
            source: e.key,
            articlesAchetes: e.value.achetes,
            articlesVendus: e.value.vendus,
            capitalInvesti: e.value.capital,
            beneficeRealise: e.value.benefice,
          ),
      ]..sort((a, b) {
        final parBenefice = b.beneficeRealise.compareTo(a.beneficeRealise);
        if (parBenefice != 0) return parBenefice;
        final parVendus = b.articlesVendus.compareTo(a.articlesVendus);
        if (parVendus != 0) return parVendus;
        return a.source.compareTo(b.source);
      });
  return sources.take(limite).toList();
}

class _AccumulateurSource {
  int achetes = 0;
  int vendus = 0;
  double capital = 0;
  double benefice = 0;
}
