import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../../stock/domain/selection_stock.dart';
import '../domain/articles_boutique.dart';

/// Mapping article -> boutique (étape 25, V15), persisté en
/// SharedPreferences. Sans stockage (tests) : en mémoire seulement.
class ArticlesBoutiqueNotifier extends Notifier<ArticlesBoutique> {
  @override
  ArticlesBoutique build() {
    try {
      return decoderArticlesBoutique(
        ref.read(sharedPrefsProvider).getString(cleArticlesBoutique),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Rattache (ou détache si [boutiqueId] null) un article.
  Future<void> rattacher(int articleId, String? boutiqueId) async {
    final nouveau = rattacherArticle(
      state,
      articleId: articleId,
      boutiqueId: boutiqueId,
    );
    await _enregistrer(nouveau);
  }

  /// Rattache en lot (V16) : un seul enregistrement pour toute la
  /// sélection du stock.
  Future<void> rattacherEnLot(
    Iterable<int> articleIds,
    String? boutiqueId,
  ) async {
    final nouveau = rattacherArticlesEnLot(
      state,
      articleIds: articleIds,
      boutiqueId: boutiqueId,
    );
    await _enregistrer(nouveau);
  }

  Future<void> _enregistrer(ArticlesBoutique nouveau) async {
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleArticlesBoutique, encoderArticlesBoutique(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final articlesBoutiqueProvider =
    NotifierProvider<ArticlesBoutiqueNotifier, ArticlesBoutique>(
      ArticlesBoutiqueNotifier.new,
    );

/// Filtre stock par boutique : null = toutes,
/// [filtreSansBoutique] = non rattachés, sinon id de boutique.
class FiltreBoutiqueNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void choisir(String? boutiqueId) => state = boutiqueId;
}

final filtreBoutiqueProvider =
    NotifierProvider<FiltreBoutiqueNotifier, String?>(
      FiltreBoutiqueNotifier.new,
    );
