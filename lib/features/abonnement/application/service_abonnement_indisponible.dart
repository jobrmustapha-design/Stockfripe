import '../domain/abonnement.dart';

/// Service utilisé dans une application publiée (iOS / Android, mode
/// release) lorsque RevenueCat n'est pas configuré.
///
/// Garde-fou : le faux fournisseur de développement accorde Premium sans
/// paiement. Il ne doit JAMAIS être actif dans une version des stores :
/// ici, aucun produit, aucun achat, Premium toujours faux.
class ServiceAbonnementIndisponible implements ServiceAbonnement {
  const ServiceAbonnementIndisponible();

  @override
  Future<List<ProduitAbonnement>> produits() async => const [];

  @override
  Future<bool> estPremium() async => false;

  @override
  Stream<bool> observerPremium() => Stream<bool>.value(false);

  @override
  Future<void> acheter(String produitId) async {
    throw StateError('Abonnements indisponibles : service non configuré.');
  }

  @override
  Future<void> restaurer() async {}

  @override
  Future<DetailsAbonnement?> details() async => null;
}
