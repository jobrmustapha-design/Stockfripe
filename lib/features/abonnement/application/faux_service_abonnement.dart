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
  static const _cleProduit = 'abonnement_produit_fictif';
  static const _cleDebut = 'abonnement_debut_fictif';
  static const _cleRenouvellement = 'abonnement_renouvellement_fictif';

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
    final produit = produitsFictifs.firstWhere((p) => p.id == produitId);
    final maintenant = DateTime.now();
    final renouvellement = produit.periode == 'an'
        ? DateTime(maintenant.year + 1, maintenant.month, maintenant.day)
        : DateTime(maintenant.year, maintenant.month + 1, maintenant.day);
    await _prefs.setBool(_clePremium, true);
    await _prefs.setString(_cleProduit, produitId);
    await _prefs.setString(_cleDebut, maintenant.toIso8601String());
    await _prefs.setString(
      _cleRenouvellement,
      renouvellement.toIso8601String(),
    );
    _controleur.add(true);
  }

  @override
  Future<DetailsAbonnement?> details() async {
    if (!await estPremium()) return null;
    final debut = _prefs.getString(_cleDebut);
    final renouvellement = _prefs.getString(_cleRenouvellement);
    final dateDebut = debut == null ? null : DateTime.tryParse(debut);
    return DetailsAbonnement(
      produitId: _prefs.getString(_cleProduit),
      dateDebut: dateDebut,
      dateRenouvellement: renouvellement == null
          ? null
          : DateTime.tryParse(renouvellement),
      // Essai simulé : 7 premiers jours après l'achat fictif.
      enEssai:
          dateDebut != null && DateTime.now().difference(dateDebut).inDays < 7,
    );
  }

  @override
  Future<void> restaurer() async {
    // Le faux fournisseur « restaure » l'état persisté localement.
    _controleur.add(await estPremium());
  }
}
