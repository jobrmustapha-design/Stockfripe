import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/dormants.dart';

/// Dates de repost par article (id -> date), persistées en
/// SharedPreferences. Sans stockage (tests) : en mémoire seulement.
class RepostsNotifier extends Notifier<Map<int, DateTime>> {
  @override
  Map<int, DateTime> build() {
    try {
      return decoderReposts(
        ref.read(sharedPrefsProvider).getString(cleReposts),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Enregistre un repost maintenant : l'alerte de dormance repart
  /// de cette date.
  Future<void> marquerReposte(int articleId, {DateTime? date}) async {
    state = {...state, articleId: date ?? DateTime.now()};
    await _enregistrer();
  }

  /// Repost en lot (V16) : un seul enregistrement pour toute la
  /// sélection du stock.
  Future<void> marquerRepostesEnLot(Iterable<int> articleIds) async {
    final maintenant = DateTime.now();
    state = {...state, for (final id in articleIds) id: maintenant};
    await _enregistrer();
  }

  Future<void> _enregistrer() async {
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleReposts, encoderReposts(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final repostsProvider = NotifierProvider<RepostsNotifier, Map<int, DateTime>>(
  RepostsNotifier.new,
);
