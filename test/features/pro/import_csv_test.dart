import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/reglages/domain/export_csv.dart';
import 'package:stockfripe/features/reglages/domain/import_csv.dart';

void main() {
  final maintenant = DateTime(2026, 12, 12);

  group('import CSV articles', () {
    test('format point-virgule avec en-tête et montants FR', () {
      final r = analyserCsvArticles(
        'nom;categorie;prix_achat;date_achat;prix_vente_vise;plateforme;'
        'lieu_achat\n'
        'Veste en jean;Vêtements;8,50;01/11/2026;25;Vinted;Brocante\n'
        'Console rétro;Électronique;25;;45;eBay;',
        maintenant,
      );
      expect(r.erreurs, isEmpty);
      expect(r.articles.length, 2);
      expect(r.articles.first.prixAchat, closeTo(8.5, 0.001));
      expect(r.articles.first.dateAchat, DateTime(2026, 11, 1));
      expect(r.articles.first.prixVenteVise, 25);
      // Date vide : date du jour injectée.
      expect(r.articles.last.dateAchat, maintenant);
    });

    test('format virgule, champs entre guillemets', () {
      final r = analyserCsvArticles(
        '"Robe, été",Vêtements,12.50,2026-10-03,30,Vinted,',
        maintenant,
      );
      expect(r.erreurs, isEmpty);
      expect(r.articles.single.nom, 'Robe, été');
      expect(r.articles.single.prixAchat, closeTo(12.5, 0.001));
      expect(r.articles.single.dateAchat, DateTime(2026, 10, 3));
    });

    test('erreurs ligne par ligne sans bloquer les lignes valides', () {
      final r = analyserCsvArticles(
        ';Vêtements;10\n'
        'Sac;Vêtements;abc\n'
        'Chaussures;Vêtements;15;32/13/2026\n'
        'Manteau;Vêtements;20;01/12/2026',
        maintenant,
      );
      expect(r.articles.length, 1);
      expect(r.articles.single.nom, 'Manteau');
      expect(r.erreurs.length, 3);
      expect(r.erreurs.first, contains('Ligne 1'));
      expect(r.erreurs.last, contains('Ligne 3'));
    });

    test('texte vide : rien à importer, aucune erreur', () {
      final r = analyserCsvArticles('  \n\n', maintenant);
      expect(r.articles, isEmpty);
      expect(r.erreurs, isEmpty);
    });
  });

  group('livre des recettes', () {
    VenteAvecArticle vente(int id, DateTime date, double prix) {
      return VenteAvecArticle(
        vente: Vente(
          id: id,
          articleId: id,
          prixReel: prix,
          dateVente: date,
          fraisReels: 2,
          plateforme: 'Vinted',
        ),
        article: Article(
          id: id,
          nom: 'Article $id',
          categorie: 'Divers',
          dateAchat: DateTime(2026, 1, 1),
          prixAchat: 10,
          lieuAchat: '',
          statut: 'vendu',
          fraisEnvoiEstime: 0,
          autresFrais: 0,
          plateforme: 'Vinted',
          creeLe: DateTime(2026),
        ),
      );
    }

    test('trié par date croissante avec en-tête dédié', () {
      final csv = genererCsvLivreRecettes([
        vente(2, DateTime(2026, 12, 5), 40),
        vente(1, DateTime(2026, 11, 2), 30),
      ]);
      final lignes = csv.split('\n');
      expect(lignes.first, enteteCsvLivreRecettes);
      expect(lignes[1], contains('02/11/2026'));
      expect(lignes[1], contains('30,00'));
      expect(lignes[1], contains('18,00')); // marge 30 - 2 - 10
      expect(lignes[2], contains('05/12/2026'));
    });
  });
}
