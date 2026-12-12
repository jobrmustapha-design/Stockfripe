import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../stock/application/stock_providers.dart';
import '../domain/statistiques.dart';

/// Statistiques du tableau de bord, recalculées à chaque changement.
final statistiquesProvider = Provider<AsyncValue<Statistiques>>((ref) {
  final ventes = ref.watch(ventesProvider);
  final articles = ref.watch(articlesProvider);

  if (ventes.hasError) {
    return AsyncError(ventes.error!, ventes.stackTrace ?? StackTrace.current);
  }
  if (articles.hasError) {
    return AsyncError(
      articles.error!,
      articles.stackTrace ?? StackTrace.current,
    );
  }
  final listeVentes = ventes.value;
  final listeArticles = articles.value;
  if (listeVentes == null || listeArticles == null) {
    return const AsyncLoading();
  }
  return AsyncData(
    calculerStatistiques(listeVentes, listeArticles, DateTime.now()),
  );
});
