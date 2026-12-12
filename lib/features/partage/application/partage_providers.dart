import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/journal_article.dart';

/// Journal des modifications par article (étape 23, V13), persisté
/// localement en SharedPreferences. Sans stockage (tests) : en
/// mémoire seulement, comme l'historique des prix.
class JournalArticleNotifier extends Notifier<JournalArticles> {
  @override
  JournalArticles build() {
    try {
      return decoderJournalArticles(
        ref.read(sharedPrefsProvider).getString(cleJournalArticle),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Enregistre un événement dans le journal de l'article.
  Future<void> enregistrer({
    required int articleId,
    required TypeEvenementArticle type,
    required String detail,
  }) async {
    final nouveau = ajouterEvenementJournal(
      state,
      articleId: articleId,
      type: type,
      detail: detail,
    );
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleJournalArticle, encoderJournalArticles(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final journalArticleProvider =
    NotifierProvider<JournalArticleNotifier, JournalArticles>(
      JournalArticleNotifier.new,
    );
