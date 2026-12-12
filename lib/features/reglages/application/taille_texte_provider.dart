import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/taille_texte.dart';
import 'theme_prefs_provider.dart';

const _cleTailleTexte = 'taille_texte';

/// Taille du texte choisie par l'utilisateur, persistée (étape 20).
/// Même mécanisme que le thème : SharedPreferences, repli mémoire
/// si indisponible (tests), défaut standard.
class TailleTexteNotifier extends Notifier<TailleTexte> {
  @override
  TailleTexte build() {
    try {
      return TailleTexte.depuisNom(
        ref.read(sharedPrefsProvider).getString(_cleTailleTexte),
      );
    } catch (_) {
      return TailleTexte.standard;
    }
  }

  Future<void> choisir(TailleTexte taille) async {
    state = taille;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(_cleTailleTexte, taille.name);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final tailleTexteProvider = NotifierProvider<TailleTexteNotifier, TailleTexte>(
  TailleTexteNotifier.new,
);
