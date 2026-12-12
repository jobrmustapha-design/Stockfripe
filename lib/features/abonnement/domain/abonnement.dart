/// Abstraction du service d'abonnement (étape 6).
///
/// Le paywall n'utilise QUE cette interface : les produits et leurs prix
/// viennent du fournisseur (jamais codés en dur dans l'interface).
/// L'implémentation de développement est [FauxServiceAbonnement] ;
/// l'implémentation RevenueCat (`purchases_flutter`) la remplacera sans
/// toucher aux écrans, une fois le compte créé (voir docs/MANUAL_STEPS.md).
library;

/// Nombre maximal d'articles actifs (en stock + en vente) en version
/// gratuite. Au-delà, l'abonnement est requis.
const plafondArticlesGratuits = 20;

/// URL de la politique de confidentialité (hébergée sur GitHub Pages).
const urlConfidentialite =
    'https://jobrmustapha-design.github.io/Stockfripe/legal/confidentialite.html';

/// URL des conditions générales d'utilisation.
const urlCgu =
    'https://jobrmustapha-design.github.io/Stockfripe/legal/cgu.html';

/// Un produit d'abonnement tel que fourni par le store (ou le faux
/// fournisseur de développement).
class ProduitAbonnement {
  const ProduitAbonnement({
    required this.id,
    required this.titre,
    required this.prixFormate,
    required this.periode,
    required this.essaiJours,
  });

  /// Identifiant du produit dans le store.
  final String id;

  /// Titre affiché (ex. « Premium annuel »).
  final String titre;

  /// Prix formaté tel que fourni par le store (ex. « 39,99 € »).
  final String prixFormate;

  /// « mois » ou « an ».
  final String periode;

  /// Durée d'essai gratuit en jours (0 = pas d'essai).
  final int essaiJours;
}

/// Détails de l'abonnement en cours, quand le fournisseur les connaît
/// (étape 12, V3 : écran de gestion). Tous les champs sont optionnels :
/// un fournisseur réel (RevenueCat) les remplira depuis le store.
class DetailsAbonnement {
  const DetailsAbonnement({
    this.produitId,
    this.dateDebut,
    this.dateRenouvellement,
    this.enEssai = false,
  });

  /// Identifiant du produit souscrit (ex. « premium_annuel »).
  final String? produitId;

  /// Date de début de la période en cours.
  final DateTime? dateDebut;

  /// Date du prochain renouvellement automatique.
  final DateTime? dateRenouvellement;

  /// Vrai pendant l'essai gratuit.
  final bool enEssai;
}

/// Usage du plafond gratuit (étape 12, V3) : logique pure testée.
class UsageAbonnement {
  const UsageAbonnement({
    required this.premium,
    required this.articlesActifs,
    required this.plafond,
  });

  final bool premium;
  final int articlesActifs;
  final int plafond;

  /// Progression vers le plafond (0 à 1+), 0 en Premium (illimité).
  double get progression =>
      premium || plafond <= 0 ? 0 : articlesActifs / plafond;

  /// Places restantes en gratuit (null = illimité en Premium).
  int? get placesRestantes =>
      premium ? null : (plafond - articlesActifs).clamp(0, plafond);

  bool get plafondAtteint => !premium && articlesActifs >= plafond;

  /// On approche du plafond (≥ 80 % en gratuit).
  bool get approche => !premium && !plafondAtteint && progression >= 0.8;
}

UsageAbonnement usageAbonnement({
  required bool premium,
  required int articlesActifs,
  int plafond = plafondArticlesGratuits,
}) =>
    UsageAbonnement(
      premium: premium,
      articlesActifs: articlesActifs,
      plafond: plafond,
    );

/// Liens officiels de gestion d'abonnement des stores.
const urlGestionAbonnementApple =
    'https://apps.apple.com/account/subscriptions';
const urlGestionAbonnementGoogle =
    'https://play.google.com/store/account/subscriptions';

/// Contrat du service d'abonnement.
abstract class ServiceAbonnement {
  /// Produits disponibles, prix lus depuis le fournisseur.
  Future<List<ProduitAbonnement>> produits();

  /// État courant de l'abonnement.
  Future<bool> estPremium();

  /// Flux de l'état premium (mis à jour après achat/restauration).
  Stream<bool> observerPremium();

  /// Lance l'achat d'un produit.
  Future<void> acheter(String produitId);

  /// Restaure les achats (obligatoire pour l'App Store).
  Future<void> restaurer();

  /// Détails de l'abonnement en cours, si le fournisseur les connaît.
  /// Implémentation par défaut : inconnus (null), pour ne pas casser
  /// les fournisseurs existants.
  Future<DetailsAbonnement?> details() async => null;
}
