import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:purchases_flutter/purchases_flutter.dart';

import '../domain/abonnement.dart';
import '../domain/abonnement_produits.dart';

/// Vrai service d'abonnement : achats App Store / Google Play via
/// RevenueCat (`purchases_flutter`).
///
/// Il n'est activé que si une clé publique RevenueCat est fournie à la
/// compilation (voir docs/MANUAL_STEPS.md, section 3) :
///
/// ```
/// flutter build appbundle \
///   --dart-define=REVENUECAT_API_KEY_ANDROID=goog_xxx
/// flutter build ipa \
///   --dart-define=REVENUECAT_API_KEY_IOS=appl_xxx
/// ```
///
/// Ces clés sont des clés SDK **publiques** (faites pour être embarquées
/// dans l'app) ; ne jamais y mettre une clé secrète.
class RevenueCatServiceAbonnement implements ServiceAbonnement {
  RevenueCatServiceAbonnement._();

  /// Identifiant du droit (« entitlement ») RevenueCat qui active Premium :
  /// à créer sous ce nom dans le tableau de bord RevenueCat.
  static const droitPremium = 'premium';

  static const _cleAndroid = String.fromEnvironment(
    'REVENUECAT_API_KEY_ANDROID',
  );
  static const _cleIos = String.fromEnvironment('REVENUECAT_API_KEY_IOS');

  /// Configure RevenueCat et retourne le service, ou `null` si aucune clé
  /// n'est fournie pour cette plateforme (web, bureau, clé absente).
  static Future<RevenueCatServiceAbonnement?> creerSiConfigure() async {
    if (kIsWeb) return null;
    final cle = switch (defaultTargetPlatform) {
      TargetPlatform.android => _cleAndroid,
      TargetPlatform.iOS => _cleIos,
      _ => '',
    };
    if (cle.isEmpty) return null;
    await Purchases.configure(PurchasesConfiguration(cle));
    return RevenueCatServiceAbonnement._();
  }

  static bool _actif(CustomerInfo info) =>
      info.entitlements.active.containsKey(droitPremium);

  @override
  Future<List<ProduitAbonnement>> produits() async {
    final offres = await Purchases.getOfferings();
    final courante = offres.current;
    if (courante == null) return const [];
    return [for (final p in courante.availablePackages) _versProduit(p)];
  }

  ProduitAbonnement _versProduit(Package forfait) {
    final produit = forfait.storeProduct;
    final type = switch (forfait.packageType) {
      PackageType.monthly => TypeForfait.mensuel,
      PackageType.annual => TypeForfait.annuel,
      PackageType.weekly => TypeForfait.hebdomadaire,
      _ => TypeForfait.autre,
    };
    final intro = produit.introductoryPrice;
    var essai = 0;
    if (intro != null && intro.price == 0) {
      final unite = switch (intro.periodUnit) {
        PeriodUnit.day => UnitePeriode.jour,
        PeriodUnit.week => UnitePeriode.semaine,
        PeriodUnit.month => UnitePeriode.mois,
        PeriodUnit.year => UnitePeriode.an,
        _ => null,
      };
      if (unite != null) {
        essai = joursEssai(intro.periodNumberOfUnits * intro.cycles, unite);
      }
    }
    return ProduitAbonnement(
      id: produit.identifier,
      titre: titreProduit(type, produit.title),
      prixFormate: produit.priceString,
      periode: libellePeriode(type),
      essaiJours: essai,
    );
  }

  @override
  Future<bool> estPremium() async => _actif(await Purchases.getCustomerInfo());

  @override
  Stream<bool> observerPremium() {
    late final StreamController<bool> controleur;
    void ecouteur(CustomerInfo info) {
      if (!controleur.isClosed) controleur.add(_actif(info));
    }

    controleur = StreamController<bool>(
      onListen: () async {
        Purchases.addCustomerInfoUpdateListener(ecouteur);
        try {
          final actif = await estPremium();
          if (!controleur.isClosed) controleur.add(actif);
        } catch (_) {
          // Hors ligne au démarrage : on ne bloque pas l'app, l'écouteur
          // corrigera l'état dès que RevenueCat aura une réponse.
          if (!controleur.isClosed) controleur.add(false);
        }
      },
      onCancel: () => Purchases.removeCustomerInfoUpdateListener(ecouteur),
    );
    return controleur.stream;
  }

  @override
  Future<void> acheter(String produitId) async {
    final offres = await Purchases.getOfferings();
    final forfaits = offres.current?.availablePackages ?? const <Package>[];
    final forfait = forfaits
        .where((f) => f.storeProduct.identifier == produitId)
        .firstOrNull;
    if (forfait == null) {
      throw StateError('Produit introuvable : $produitId');
    }
    try {
      await Purchases.purchase(PurchaseParams.package(forfait));
    } on PlatformException catch (erreur) {
      // L'utilisateur a fermé la fenêtre d'achat : ce n'est pas une erreur.
      if (PurchasesErrorHelper.getErrorCode(erreur) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return;
      }
      rethrow;
    }
  }

  @override
  Future<void> restaurer() async {
    await Purchases.restorePurchases();
  }

  @override
  Future<DetailsAbonnement?> details() async {
    final info = await Purchases.getCustomerInfo();
    final droit = info.entitlements.active[droitPremium];
    if (droit == null) return null;
    String produitId = droit.productIdentifier;
    try {
      produitId = rapprocherIdProduit(
        droit.productIdentifier,
        (await produits()).map((p) => p.id),
      );
    } catch (_) {
      // Catalogue indisponible : on garde l'identifiant du droit.
    }
    return DetailsAbonnement(
      produitId: produitId,
      dateDebut: DateTime.tryParse(droit.latestPurchaseDate)?.toLocal(),
      dateRenouvellement: droit.willRenew
          ? DateTime.tryParse(droit.expirationDate ?? '')?.toLocal()
          : null,
      enEssai: droit.periodType == PeriodType.trial,
    );
  }
}
