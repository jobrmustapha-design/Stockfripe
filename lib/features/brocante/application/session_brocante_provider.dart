import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/session_brocante.dart';

const _cleSession = 'session_brocante';

/// Session brocante en cours (null = aucune), persistée dans
/// SharedPreferences : elle survit à un redémarrage de l'app et peut
/// être reprise ou clôturée au retour sur l'écran.
class SessionBrocanteNotifier extends Notifier<SessionBrocante?> {
  @override
  SessionBrocante? build() {
    try {
      final brut = ref.read(sharedPrefsProvider).getString(_cleSession);
      if (brut == null || brut.isEmpty) return null;
      return SessionBrocante.depuisJson(
        jsonDecode(brut) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> demarrer({required double budget, required String lieu}) async {
    state = SessionBrocante(
      budget: budget,
      lieu: lieu.trim(),
      debut: DateTime.now(),
      achats: const [],
    );
    await _persister();
  }

  Future<void> ajouterAchat(AchatBrocante achat) async {
    final session = state;
    if (session == null) return;
    state = session.avecAchat(achat);
    await _persister();
  }

  /// Clôture la session et renvoie son résumé (pour l'écran de fin).
  Future<SessionBrocante?> terminer() async {
    final session = state;
    state = null;
    try {
      await ref.read(sharedPrefsProvider).remove(_cleSession);
    } catch (_) {
      // Pas de stockage (tests) : la clôture reste en mémoire.
    }
    return session;
  }

  Future<void> _persister() async {
    try {
      final session = state;
      if (session == null) return;
      await ref
          .read(sharedPrefsProvider)
          .setString(_cleSession, jsonEncode(session.versJson()));
    } catch (_) {
      // Pas de stockage (tests) : la session reste en mémoire.
    }
  }
}

final sessionBrocanteProvider =
    NotifierProvider<SessionBrocanteNotifier, SessionBrocante?>(
      SessionBrocanteNotifier.new,
    );
