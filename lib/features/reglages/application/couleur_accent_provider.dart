import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/couleur_accent.dart';
import 'theme_prefs_provider.dart';

const _cleAccent = 'couleur_accent';

/// Nuance de bleu choisie par l'utilisateur, persistée (étape 16).
/// Même mécanisme que le thème : SharedPreferences, repli mémoire
/// si indisponible (tests), défaut bleu royal.
class CouleurAccentNotifier extends Notifier<NuanceBleue> {
  @override
  NuanceBleue build() {
    try {
      return NuanceBleue.depuisNom(
        ref.read(sharedPrefsProvider).getString(_cleAccent),
      );
    } catch (_) {
      return NuanceBleue.royal;
    }
  }

  Future<void> choisir(NuanceBleue nuance) async {
    state = nuance;
    try {
      await ref.read(sharedPrefsProvider).setString(_cleAccent, nuance.name);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final couleurAccentProvider =
    NotifierProvider<CouleurAccentNotifier, NuanceBleue>(
      CouleurAccentNotifier.new,
    );
