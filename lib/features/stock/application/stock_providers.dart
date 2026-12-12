import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';

/// Texte de recherche de la liste d'articles.
class RechercheNotifier extends Notifier<String> {
  @override
  String build() => '';

  void changer(String valeur) => state = valeur;
}

final rechercheProvider = NotifierProvider<RechercheNotifier, String>(
  RechercheNotifier.new,
);

/// Filtre de statut (null = tous).
class FiltreStatutNotifier extends Notifier<StatutArticle?> {
  @override
  StatutArticle? build() => null;

  void choisir(StatutArticle? statut) => state = statut;
}

final filtreStatutProvider =
    NotifierProvider<FiltreStatutNotifier, StatutArticle?>(
      FiltreStatutNotifier.new,
    );

/// Tri de la liste d'articles.
class TriNotifier extends Notifier<TriArticles> {
  @override
  TriArticles build() => TriArticles.dateRecente;

  void choisir(TriArticles tri) => state = tri;
}

final triProvider = NotifierProvider<TriNotifier, TriArticles>(TriNotifier.new);

/// Articles filtrés, recherchés et triés.
final articlesProvider = StreamProvider<List<Article>>((ref) {
  final base = ref.watch(baseDeDonneesProvider);
  return base.observerArticles(
    recherche: ref.watch(rechercheProvider),
    statut: ref.watch(filtreStatutProvider),
    tri: ref.watch(triProvider),
  );
});

/// Nombre d'articles non vendus (sert au plafond gratuit, étape 6).
final nombreArticlesActifsProvider = Provider<int>((ref) {
  final articles = ref.watch(articlesProvider).value ?? const [];
  return articles.where((a) => a.statut != StatutArticle.vendu.code).length;
});

/// Ventes avec leur article.
final ventesProvider = StreamProvider<List<VenteAvecArticle>>((ref) {
  final base = ref.watch(baseDeDonneesProvider);
  return base.observerVentes();
});

/// Tous les articles, sans filtre (bilan, stock dormant, import CSV).
final tousArticlesProvider = StreamProvider<List<Article>>((ref) {
  final base = ref.watch(baseDeDonneesProvider);
  return base.observerArticles();
});

/// Filtre « stock dormant » (actifs depuis 30 jours et plus, étape 10).
class FiltreDormantsNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void choisir(bool valeur) => state = valeur;
}

final filtreDormantsProvider = NotifierProvider<FiltreDormantsNotifier, bool>(
  FiltreDormantsNotifier.new,
);

/// Filtre de catégorie (null = toutes, étape 14).
class FiltreCategorieNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void choisir(String? categorie) => state = categorie;
}

final filtreCategorieProvider =
    NotifierProvider<FiltreCategorieNotifier, String?>(
      FiltreCategorieNotifier.new,
    );

/// Filtre de plateforme (null = toutes, étape 14).
class FiltrePlateformeNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void choisir(String? plateforme) => state = plateforme;
}

final filtrePlateformeProvider =
    NotifierProvider<FiltrePlateformeNotifier, String?>(
      FiltrePlateformeNotifier.new,
    );
