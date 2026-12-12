import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calcul/domain/prix_plancher.dart';
import 'theme_prefs_provider.dart';

/// Préférences pro persistées (étape 10) : cotisations et objectif
/// mensuel. Même mécanisme que le thème : SharedPreferences, repli
/// mémoire si indisponible (tests).

const _cleStatut = 'cotisations_statut';
const _cleTaux = 'cotisations_taux';
const _cleObjectif = 'objectif_mensuel';

/// Réglage des cotisations : statut + taux appliqué au CA.
class ReglageCotisations {
  const ReglageCotisations({required this.statut, required this.taux});

  final StatutCotisations statut;

  /// Taux (0,123 = 12,3 %).
  final double taux;
}

class CotisationsNotifier extends Notifier<ReglageCotisations> {
  @override
  ReglageCotisations build() {
    try {
      final prefs = ref.read(sharedPrefsProvider);
      final statut = StatutCotisations.depuisNom(prefs.getString(_cleStatut));
      final taux = prefs.getDouble(_cleTaux) ?? statut.tauxDefaut;
      return ReglageCotisations(statut: statut, taux: taux);
    } catch (_) {
      return const ReglageCotisations(
        statut: StatutCotisations.microBic,
        taux: 0.123,
      );
    }
  }

  Future<void> choisirStatut(StatutCotisations statut) async {
    state = ReglageCotisations(statut: statut, taux: statut.tauxDefaut);
    await _persister();
  }

  /// Taux personnalisé saisi en pourcentage (12,3 pour 12,3 %).
  Future<void> choisirTauxPourcent(double pourcent) async {
    state = ReglageCotisations(
      statut: StatutCotisations.personnalise,
      taux: pourcent / 100,
    );
    await _persister();
  }

  Future<void> _persister() async {
    try {
      final prefs = ref.read(sharedPrefsProvider);
      await prefs.setString(_cleStatut, state.statut.name);
      await prefs.setDouble(_cleTaux, state.taux);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final cotisationsProvider =
    NotifierProvider<CotisationsNotifier, ReglageCotisations>(
      CotisationsNotifier.new,
    );

/// Objectif de bénéfice mensuel en euros (0 = pas d'objectif).
class ObjectifMensuelNotifier extends Notifier<double> {
  @override
  double build() {
    try {
      return ref.read(sharedPrefsProvider).getDouble(_cleObjectif) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> choisir(double objectif) async {
    state = objectif < 0 ? 0 : objectif;
    try {
      await ref.read(sharedPrefsProvider).setDouble(_cleObjectif, state);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final objectifMensuelProvider =
    NotifierProvider<ObjectifMensuelNotifier, double>(
      ObjectifMensuelNotifier.new,
    );

const _cleObjectifAnnuel = 'objectif_annuel';

/// Objectif de bénéfice annuel en euros (0 = désactivé, étape 22).
class ObjectifAnnuelNotifier extends Notifier<double> {
  @override
  double build() {
    try {
      return ref.read(sharedPrefsProvider).getDouble(_cleObjectifAnnuel) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> choisir(double objectif) async {
    state = objectif < 0 ? 0 : objectif;
    try {
      await ref.read(sharedPrefsProvider).setDouble(_cleObjectifAnnuel, state);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final objectifAnnuelProvider = NotifierProvider<ObjectifAnnuelNotifier, double>(
  ObjectifAnnuelNotifier.new,
);
