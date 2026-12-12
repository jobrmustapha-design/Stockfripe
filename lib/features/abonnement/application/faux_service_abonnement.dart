import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/abonnement.dart';

/// Faux fournisseur d'abonnement pour le développement.
///
/// Simule les produits du store (les prix viennent d'ici, jamais de
/// l'interface) et persiste l'état premium localement. Sera remplacé par
/// l'implémentation RevenueCat sans changement des écrans.
class FauxServiceAbonnement implements ServiceAbonnement {
  FauxServiceAbonnement(this._prefs);

  final SharedPreferences _prefs;
  static const _clePremium = 'abonnement_premium_fictif';

  final _controleur = StreamController<bool>.broadcast();

  /// Produits simulés : mêmes formes que ceux des stores.
  static const produitsFictifs = <ProduitAbonnement>[
    ProduitAbonnement(
      id: 'premium_mensuel',
      titre: 'Premium mensuel',
      prixFormate: '4,99 €',
      periode: 'mois',
      essaiJours: 7,
    ),
    ProduitAbonnement(
      id: 'premium_annuel',
      titre: 'Premium annuel',
      prixFormate: '39,99 €',
      periode: 'an',
      essaiJours: 7,
    ),
  ];

  @override
  Future<List<ProduitAbonnement>> produits() async => produitsFictifs;

  @override
  Future<bool> estPremium() async => _prefs.getBool(_clePremium) ?? false;

  @override
  Stream<bool> observerPremium() async* {
    yield await estPremium();
    yield* _controleur.stream;
  }

  @override
  Future<void> acheter(String produitId) async {
    final existe = produitsFictifs.any((p) => p.id == produitId);
    if (!existe) {
      throw ArgumentError('Produit inconnu : $produitId');
    }
    await _prefs.setBool(_clePremium, true);
    _controleur.add(true);
  }

  @override
  Future<void> restaurer() async {
    // Le faux fournisseur « restaure » l'état persisté localement.
    _controleur.add(await estPremium());
  }
}
