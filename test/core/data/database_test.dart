import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';

import '../../helpers.dart';

void main() {
  late BaseDeDonnees base;

  setUp(() {
    base = baseEnMemoire();
  });

  tearDown(() async {
    await base.close();
  });

  Future<int> ajouterArticle({
    String nom = 'Veste en jean',
    double prixAchat = 8,
    String statut = 'en_stock',
    DateTime? dateAchat,
  }) {
    return base.ajouterArticle(
      ArticlesCompanion(
        nom: Value(nom),
        prixAchat: Value(prixAchat),
        dateAchat: Value(dateAchat ?? DateTime(2026, 12, 1)),
        statut: Value(statut),
      ),
    );
  }

  group('profils de frais', () {
    test('12 profils à zéro sont créés au premier démarrage', () async {
      final profils = await base.observerProfils().first;
      expect(profils.length, 12);
      expect(profils.every((p) => p.pourcentage == 0 && p.fixe == 0), isTrue);
    });

    test('majProfil crée puis met à jour', () async {
      await base.majProfil('Vinted', 0.05, 0.70);
      var profils = await base.observerProfils().first;
      var vinted = profils.firstWhere((p) => p.plateforme == 'Vinted');
      expect(vinted.pourcentage, 0.05);
      expect(vinted.fixe, 0.70);

      await base.majProfil('Vinted', 0.08, 0);
      profils = await base.observerProfils().first;
      vinted = profils.firstWhere((p) => p.plateforme == 'Vinted');
      expect(vinted.pourcentage, 0.08);
      expect(profils.length, 12, reason: 'pas de doublon après mise à jour');
    });
  });

  group('articles', () {
    test('ajout puis lecture avec recherche, filtre et tri', () async {
      await ajouterArticle(nom: 'Veste en jean', prixAchat: 8);
      await ajouterArticle(nom: 'Console rétro', prixAchat: 25);

      var articles = await base.observerArticles().first;
      expect(articles.length, 2);
      // Tri par défaut : date récente d'abord (même date → ordre stable
      // non garanti, on vérifie juste le contenu).
      expect(articles.map((a) => a.nom),
          containsAll(['Veste en jean', 'Console rétro']));

      articles = await base.observerArticles(recherche: 'console').first;
      expect(articles.single.nom, 'Console rétro');

      articles =
          await base.observerArticles(statut: StatutArticle.enVente).first;
      expect(articles, isEmpty);

      articles =
          await base.observerArticles(tri: TriArticles.prixDecroissant).first;
      expect(articles.first.nom, 'Console rétro');
    });

    test('modification et suppression', () async {
      final id = await ajouterArticle();
      await base.modifierArticle(ArticlesCompanion(
        id: Value(id),
        nom: const Value('Veste Carhartt'),
        prixAchat: const Value(12),
        dateAchat: Value(DateTime(2026, 12, 1)),
      ));
      var article = await base.articleParId(id);
      expect(article.nom, 'Veste Carhartt');
      expect(article.prixAchat, 12);

      await base.supprimerArticle(id);
      final articles = await base.observerArticles().first;
      expect(articles, isEmpty);
    });
  });

  group('ventes', () {
    test('marquerVendu insère la vente et passe le statut à vendu', () async {
      final id = await ajouterArticle(prixAchat: 8);
      await base.marquerVendu(
        articleId: id,
        prixReel: 20,
        dateVente: DateTime(2026, 12, 10),
        fraisReels: 3,
        plateforme: 'Vinted',
      );

      final article = await base.articleParId(id);
      expect(article.statut, StatutArticle.vendu.code);

      final ventes = await base.observerVentes().first;
      expect(ventes.single.article.nom, 'Veste en jean');
      expect(ventes.single.margeReelle, closeTo(9, 0.001));
      expect(ventes.single.delaiVenteJours, 9);
    });

    test('un article ne peut pas être vendu deux fois', () async {
      final id = await ajouterArticle();
      await base.marquerVendu(
        articleId: id,
        prixReel: 20,
        dateVente: DateTime(2026, 12, 10),
        fraisReels: 0,
        plateforme: 'Vinted',
      );
      expect(
        () => base.marquerVendu(
          articleId: id,
          prixReel: 25,
          dateVente: DateTime(2026, 12, 11),
          fraisReels: 0,
          plateforme: 'Vinted',
        ),
        throwsA(anything),
      );
    });
  });
}
