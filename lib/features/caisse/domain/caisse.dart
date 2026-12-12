import '../../../core/data/database.dart';
import '../../promotions/domain/campagnes_soldes.dart';
import '../../stock/domain/anti_doublon.dart';
import '../../stock/domain/code_inventaire.dart';
import '../../ventes/domain/recu_vente.dart';

/// Caisse brocante (étape 25, V15) : panier de vente directe en main
/// propre — articles actifs ajoutés par recherche ou code SF, prix
/// négocié par ligne, remise globale (% ou €), encaissement espèces
/// (monnaie à rendre) ou carte, reçu global partageable.
/// Logique pure testée, aucun accès base : la validation marque les
/// articles vendus via `marquerVendu` existant, au prix final réparti
/// proprement (somme des lignes = total encaissé, au centime).

/// Plateforme enregistrée pour une vente caisse (main propre).
const plateformeCaisse = 'Autre / en main propre';

/// Mode de paiement à la caisse.
enum ModePaiementCaisse {
  especes('Espèces'),
  carte('Carte');

  const ModePaiementCaisse(this.libelle);
  final String libelle;
}

/// Arrondi au centime (les prix caisse vivent au centime).
double arrondirCentime(double valeur) => (valeur * 100).round() / 100;

/// Une ligne du panier : un article, quantité 1 (pièce unique),
/// prix négocié modifiable. Le prix de départ est le prix visé,
/// sinon le prix d'achat.
class LignePanier {
  const LignePanier({
    required this.articleId,
    required this.nom,
    required this.prixInitial,
    required this.prixNegocie,
    this.promoPourcentage,
  });

  final int articleId;
  final String nom;

  /// Prix de départ (visé, sinon achat), pour montrer la négociation.
  final double prixInitial;

  /// Prix négocié à la caisse (≥ 0, au centime). En campagne soldes
  /// active (V18), il démarre au prix promo.
  final double prixNegocie;

  /// Remise de la campagne soldes active sur cet article, si elle
  /// a servi à pré-remplir le prix négocié.
  final int? promoPourcentage;

  bool get enPromo => promoPourcentage != null;

  String get code => codeInventaire(articleId);

  LignePanier copier({double? prixNegocie}) => LignePanier(
    articleId: articleId,
    nom: nom,
    prixInitial: prixInitial,
    prixNegocie: prixNegocie == null
        ? this.prixNegocie
        : arrondirCentime(prixNegocie < 0 ? 0 : prixNegocie),
    promoPourcentage: promoPourcentage,
  );

  factory LignePanier.depuisArticle(
    Article article, {
    List<CampagneSoldes> campagnes = const [],
    DateTime? maintenant,
  }) {
    final depart = article.prixVenteVise ?? article.prixAchat;
    final campagne = campagnePourArticle(
      campagnes,
      article.id,
      maintenant ?? DateTime.now(),
    );
    final promo = campagne == null
        ? null
        : prixPromoArticle(
            campagnes,
            article.id,
            article.prixVenteVise,
            maintenant ?? DateTime.now(),
          );
    return LignePanier(
      articleId: article.id,
      nom: article.nom,
      prixInitial: arrondirCentime(depart < 0 ? 0 : depart),
      prixNegocie: arrondirCentime(
        (promo ?? depart) < 0 ? 0 : (promo ?? depart),
      ),
      promoPourcentage: promo == null ? null : campagne!.pourcentage,
    );
  }
}

/// Ajoute un article au panier ; déjà présent = panier inchangé
/// (pièce unique, pas de quantité). En campagne soldes active, le
/// prix négocié démarre au prix promo (badge côté UI).
List<LignePanier> ajouterAuPanier(
  List<LignePanier> panier,
  Article article, {
  List<CampagneSoldes> campagnes = const [],
  DateTime? maintenant,
}) {
  if (article.statut == StatutArticle.vendu.code) return panier;
  if (panier.any((l) => l.articleId == article.id)) return panier;
  return [
    ...panier,
    LignePanier.depuisArticle(
      article,
      campagnes: campagnes,
      maintenant: maintenant,
    ),
  ];
}

/// Retire une ligne du panier.
List<LignePanier> retirerDuPanier(List<LignePanier> panier, int articleId) => [
  for (final l in panier)
    if (l.articleId != articleId) l,
];

/// Modifie le prix négocié d'une ligne (borné ≥ 0, au centime).
List<LignePanier> modifierPrixPanier(
  List<LignePanier> panier,
  int articleId,
  double prix,
) => [
  for (final l in panier)
    if (l.articleId == articleId) l.copier(prixNegocie: prix) else l,
];

/// Articles actifs proposables à la caisse : recherche insensible
/// aux accents sur nom/catégorie, ou code SF (complet ou partiel).
/// Les articles déjà au panier restent visibles (marqués côté UI).
List<Article> articlesCaisseDisponibles(
  List<Article> articles,
  String recherche,
) {
  final actifs = [
    for (final a in articles)
      if (a.statut != StatutArticle.vendu.code) a,
  ]..sort((a, b) => a.nom.toLowerCase().compareTo(b.nom.toLowerCase()));
  final requete = recherche.trim();
  if (requete.isEmpty) return actifs;
  final normalisee = normaliserNom(requete);
  return [
    for (final a in actifs)
      if (rechercheCorrespondAuCode(requete, a.id) ||
          (normalisee.isNotEmpty &&
              (normaliserNom(a.nom).contains(normalisee) ||
                  normaliserNom(a.categorie).contains(normalisee))))
        a,
  ];
}

/// Remise globale du panier : en pourcentage ou en euros, jamais les
/// deux. Bornée à l'application (0 à sous-total).
class RemiseCaisse {
  const RemiseCaisse.aucune() : pourcent = null, euros = null;
  const RemiseCaisse.pourcent(double valeur) : pourcent = valeur, euros = null;
  const RemiseCaisse.euros(double valeur) : euros = valeur, pourcent = null;

  final double? pourcent;
  final double? euros;

  bool get estActive => (pourcent ?? 0) > 0 || (euros ?? 0) > 0;

  /// Libellé court : « -10 % », « -5,00 € », vide si aucune.
  String get libelle {
    if (pourcent != null && pourcent! > 0) {
      final p = pourcent!;
      return '-${p == p.roundToDouble() ? p.toInt() : p.toStringAsFixed(1).replaceAll('.', ',')} %';
    }
    if (euros != null && euros! > 0) {
      return '-${formaterEurosRecu(euros!)}';
    }
    return '';
  }
}

/// Sous-total du panier (prix négociés, avant remise).
double sousTotalPanier(List<LignePanier> panier) => arrondirCentime(
  panier.fold<double>(0, (total, l) => total + l.prixNegocie),
);

/// Montant de la remise, borné entre 0 et le sous-total.
double montantRemise(double sousTotal, RemiseCaisse remise) {
  if (sousTotal <= 0) return 0;
  final brut = remise.pourcent != null
      ? sousTotal * (remise.pourcent!.clamp(0, 100) / 100)
      : (remise.euros ?? 0);
  return arrondirCentime(brut.clamp(0, sousTotal));
}

/// Total à encaisser après remise.
double totalPanier(List<LignePanier> panier, RemiseCaisse remise) {
  final sousTotal = sousTotalPanier(panier);
  return arrondirCentime(sousTotal - montantRemise(sousTotal, remise));
}

/// Monnaie à rendre pour un encaissement espèces ; null si le
/// montant reçu est insuffisant.
double? monnaieARendre(double total, double recu) {
  if (recu < total) return null;
  return arrondirCentime(recu - total);
}

/// Manque à encaisser (0 si le reçu suffit).
double manqueAEncaisser(double total, double recu) =>
    recu >= total ? 0 : arrondirCentime(total - recu);

/// Répartit la remise sur les lignes, au prorata du prix négocié,
/// pour enregistrer chaque vente à son prix final réel. Méthode des
/// plus grands restes : la somme des prix finaux vaut exactement le
/// total encaissé, au centime. Ligne à 0 € : reste à 0.
List<double> repartirRemise(List<LignePanier> panier, RemiseCaisse remise) {
  if (panier.isEmpty) return const [];
  final sousTotal = sousTotalPanier(panier);
  final total = totalPanier(panier, remise);
  if (sousTotal <= 0) return [for (final _ in panier) 0.0];

  final totalCentimes = (total * 100).round();
  // Part exacte de chaque ligne en centimes (réel), plancher + reste.
  final exactes = [
    for (final l in panier) totalCentimes * l.prixNegocie / sousTotal,
  ];
  final centimes = [for (final e in exactes) e.floor()];
  var restants = totalCentimes - centimes.fold<int>(0, (t, c) => t + c);
  final ordre = List<int>.generate(panier.length, (i) => i)
    ..sort((a, b) {
      final resteA = exactes[a] - centimes[a];
      final resteB = exactes[b] - centimes[b];
      final cmp = resteB.compareTo(resteA);
      return cmp != 0 ? cmp : a.compareTo(b);
    });
  for (final i in ordre) {
    if (restants <= 0) break;
    centimes[i] += 1;
    restants -= 1;
  }
  return [for (final c in centimes) c / 100];
}

/// Numéro du reçu global caisse : `CAI-AAAAMMJJ-HHMMSS`, dérivé de
/// l'instant d'encaissement, sans compteur à stocker.
String numeroRecuCaisse(DateTime date) {
  String deux(int v) => v.toString().padLeft(2, '0');
  return 'CAI-${date.year.toString().padLeft(4, '0')}${deux(date.month)}'
      '${deux(date.day)}-${deux(date.hour)}${deux(date.minute)}'
      '${deux(date.second)}';
}

/// Texte du reçu global, prêt à copier/partager : boutique active,
/// lignes au prix final (remise répartie), sous-total, remise,
/// total, paiement (reçu/monnaie en espèces), mention vente entre
/// particuliers. Aucun prix d'achat ni marge côté acheteur.
String texteRecuCaisse({
  required String boutique,
  required List<LignePanier> panier,
  required RemiseCaisse remise,
  required ModePaiementCaisse paiement,
  required DateTime date,
  double? recu,
}) {
  final prixFinaux = repartirRemise(panier, remise);
  final sousTotal = sousTotalPanier(panier);
  final remiseMontant = montantRemise(sousTotal, remise);
  final total = totalPanier(panier, remise);
  final nomBoutique = boutique.trim().isEmpty ? 'Ma boutique' : boutique.trim();
  final lignes = <String>[
    'REÇU DE VENTE',
    nomBoutique,
    'N° ${numeroRecuCaisse(date)}',
    'Date : ${formaterDateRecu(date)}',
    '',
    for (var i = 0; i < panier.length; i++)
      '${panier[i].nom} (${panier[i].code}) : '
          '${formaterEurosRecu(prixFinaux[i])}',
    '',
    'Sous-total : ${formaterEurosRecu(sousTotal)}',
    if (remiseMontant > 0)
      'Remise ${remise.libelle} : -${formaterEurosRecu(remiseMontant)}',
    'Total : ${formaterEurosRecu(total)}',
    'Paiement : ${paiement.libelle}',
    if (paiement == ModePaiementCaisse.especes && recu != null) ...[
      'Reçu : ${formaterEurosRecu(recu)}',
      if (monnaieARendre(total, recu) != null)
        'Monnaie rendue : ${formaterEurosRecu(monnaieARendre(total, recu)!)}',
    ],
    '',
    mentionRecu,
    'Merci pour votre achat !',
  ];
  return lignes.join('\n');
}
