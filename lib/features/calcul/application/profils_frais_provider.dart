import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/providers.dart';
import '../domain/calcul_marge.dart';

/// Profils de repli affichés le temps du premier chargement de la base.
const profilsFraisDefaut = <ProfilFrais>[
  ProfilFrais(plateforme: 'Vinted', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Leboncoin', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'eBay', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Vestiaire Collective', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Depop', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Etsy', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Amazon', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Facebook Marketplace', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Rakuten', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Back Market', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Cdiscount', pourcentage: 0, fixe: 0),
  ProfilFrais(plateforme: 'Autre / en main propre', pourcentage: 0, fixe: 0),
];

/// Profils de frais persistés en base (étape 3), exposés au domaine calcul.
///
/// Tous les profils par défaut sont à zéro (aucun tarif « officiel ») et
/// modifiables par l'utilisateur.
final profilsFraisProvider = StreamProvider<List<ProfilFrais>>((ref) {
  final base = ref.watch(baseDeDonneesProvider);
  return base.observerProfils().map(
        (lignes) => [
          for (final l in lignes)
            ProfilFrais(
              plateforme: l.plateforme,
              pourcentage: l.pourcentage,
              fixe: l.fixe,
            ),
        ],
      );
});

/// Met à jour (ou crée) le profil de frais d'une plateforme.
Future<void> majProfilFrais(WidgetRef ref, ProfilFrais profil) {
  final base = ref.read(baseDeDonneesProvider);
  return base.majProfil(profil.plateforme, profil.pourcentage, profil.fixe);
}

/// Plateforme actuellement sélectionnée dans l'écran Calcul rapide.
class PlateformeSelectionneeNotifier extends Notifier<String> {
  @override
  String build() => 'Vinted';

  void choisir(String plateforme) => state = plateforme;
}

final plateformeSelectionneeProvider =
    NotifierProvider<PlateformeSelectionneeNotifier, String>(
  PlateformeSelectionneeNotifier.new,
);
