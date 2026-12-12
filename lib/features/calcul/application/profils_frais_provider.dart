import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/calcul_marge.dart';

/// Profils de frais par défaut.
///
/// Tous à zéro volontairement : aucun taux « officiel » n'est codé en dur.
/// L'utilisateur renseigne les frais réels de ses plateformes (ils changent)
/// depuis l'écran Calcul rapide ou les Réglages. Voir docs/DECISIONS.md, D11.
const profilsFraisParDefaut = <ProfilFrais>[
  ProfilFrais(plateforme: 'Vinted', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Leboncoin', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Vestiaire Collective', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'eBay', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Autre / en main propre', pourcentage: 0, fixe: 0),
];

/// Profils de frais modifiables par l'utilisateur.
///
/// Étape 2 : en mémoire uniquement. La persistance arrive avec la base
/// locale (étape 3) et l'écran Réglages (étape 5).
class ProfilsFraisNotifier extends Notifier<List<ProfilFrais>> {
  @override
  List<ProfilFrais> build() => List.of(profilsFraisParDefaut);

  /// Met à jour le profil d'une plateforme.
  void mettreAJour(ProfilFrais profil) {
    state = [
      for (final p in state) p.plateforme == profil.plateforme ? profil : p,
    ];
  }
}

final profilsFraisProvider =
    NotifierProvider<ProfilsFraisNotifier, List<ProfilFrais>>(
  ProfilsFraisNotifier.new,
);

/// Plateforme actuellement sélectionnée dans l'écran Calcul rapide.
class PlateformeSelectionneeNotifier extends Notifier<String> {
  @override
  String build() => profilsFraisParDefaut.first.plateforme;

  void choisir(String plateforme) => state = plateforme;
}

final plateformeSelectionneeProvider =
    NotifierProvider<PlateformeSelectionneeNotifier, String>(
  PlateformeSelectionneeNotifier.new,
);
