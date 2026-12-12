import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/rappels_repost.dart';

/// Rappels de repost planifiés (étape 25, V15), persistés en
/// SharedPreferences. Sans stockage (tests) : en mémoire seulement.
class RappelsRepostNotifier extends Notifier<List<RappelRepost>> {
  @override
  List<RappelRepost> build() {
    try {
      return decoderRappelsRepost(
        ref.read(sharedPrefsProvider).getString(cleRappelsRepost),
      );
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persister() async {
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleRappelsRepost, encoderRappelsRepost(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  /// Planifie (ou replanifie) le repost d'un article.
  Future<void> planifier(int articleId, DateTime echeance) async {
    state = planifierRappel(state, articleId: articleId, echeance: echeance);
    await _persister();
  }

  /// Efface le rappel (repost fait, ou annulé par l'utilisateur).
  Future<void> effacer(int articleId) async {
    state = effacerRappel(state, articleId);
    await _persister();
  }
}

final rappelsRepostProvider =
    NotifierProvider<RappelsRepostNotifier, List<RappelRepost>>(
      RappelsRepostNotifier.new,
    );
