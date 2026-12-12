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
}
