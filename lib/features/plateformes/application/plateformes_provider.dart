import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/plateforme.dart';

const _clePlateformes = 'plateformes_v1';

/// Liste des plateformes (catalogue + personnalisées), persistée en
/// SharedPreferences (JSON). Repli catalogue si stockage indisponible
/// (tests) ou données illisibles.
class PlateformesNotifier extends Notifier<List<PlateformeInfo>> {
  @override
  List<PlateformeInfo> build() {
    try {
      final brut = ref.read(sharedPrefsProvider).getString(_clePlateformes);
      if (brut == null || brut.isEmpty) {
        return List.of(cataloguePlateformes);
      }
      final decode = jsonDecode(brut);
      if (decode is! List) return List.of(cataloguePlateformes);
      final liste = [for (final e in decode) ?PlateformeInfo.fromJson(e)];
      return fusionnerCatalogue(liste);
    } catch (_) {
      return List.of(cataloguePlateformes);
    }
  }

  Future<void> _persister() async {
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(
            _clePlateformes,
            jsonEncode([for (final p in state) p.toJson()]),
          );
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }

  /// Ajoute une plateforme personnalisée. Retourne l'erreur éventuelle.
  Future<String?> ajouter(PlateformeInfo plateforme) async {
    final erreur = validerNomPlateforme(state, plateforme.nom);
    if (erreur != null) return erreur;
    state = [...state, plateforme];
    await _persister();
    return null;
  }

  /// Modifie une plateforme (badge, activation ; renommage réservé aux
  /// personnalisées pour garder la compatibilité des données).
  Future<String?> modifier(String nomActuel, PlateformeInfo nouvelle) async {
    final erreur = validerNomPlateforme(
      state,
      nouvelle.nom,
      nomActuel: nomActuel,
    );
    if (erreur != null) return erreur;
    state = [
      for (final p in state)
        if (p.nom == nomActuel) nouvelle else p,
    ];
    await _persister();
    return null;
  }

  /// Active/désactive une plateforme dans les sélecteurs. Au moins une
  /// plateforme doit rester active.
  Future<bool> basculerActive(String nom) async {
    final actives = state.where((p) => p.active).length;
    final cible = state.firstWhere((p) => p.nom == nom);
    if (cible.active && actives <= 1) return false;
    state = [
      for (final p in state)
        if (p.nom == nom) p.copyWith(active: !p.active) else p,
    ];
    await _persister();
    return true;
  }

  /// Supprime une plateforme personnalisée (le catalogue se désactive,
  /// il ne se supprime pas). Les articles/ventes existants conservent
  /// leur nom de plateforme en base.
  Future<bool> supprimer(String nom) async {
    final cible = state.firstWhere((p) => p.nom == nom);
    if (!cible.personnalisee) return false;
    state = [
      for (final p in state)
        if (p.nom != nom) p,
    ];
    await _persister();
    return true;
  }
}

final plateformesProvider =
    NotifierProvider<PlateformesNotifier, List<PlateformeInfo>>(
      PlateformesNotifier.new,
    );

/// Plateformes actives uniquement (sélecteurs).
final plateformesActivesProvider = Provider<List<PlateformeInfo>>((ref) {
  return [
    for (final p in ref.watch(plateformesProvider))
      if (p.active) p,
  ];
});
