import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/reglages/domain/export_csv.dart';

VenteAvecArticle venteTest({
  required String nom,
  required String categorie,
  required double prixAchat,
  required double prixReel,
  required double fraisReels,
  required String plateforme,
}) {
  return VenteAvecArticle(
    vente: Vente(
      id: 1,
      articleId: 1,
      prixReel: prixReel,
      dateVente: DateTime(2026, 12, 10),
      fraisReels: fraisReels,
      plateforme: plateforme,
    ),
    article: Article(
      id: 1,
      nom: nom,
      categorie: categorie,
      dateAchat: DateTime(2026, 12, 1),
      prixAchat: prixAchat,
      lieuAchat: '',
      statut: 'vendu',
      fraisEnvoiEstime: 0,
      autresFrais: 0,
      plateforme: plateforme,
      creeLe: DateTime(2026),
    ),
  );
}

void main() {
  group('genererCsvVentes', () {
    test('sans vente : seulement l’en-tête', () {
      expect(genererCsvVentes([]), enteteCsvVentes);
    });

    test('une vente : ligne complète au format français', () {
      final csv = genererCsvVentes([
        venteTest(
          nom: 'Veste en jean',
          categorie: 'Vêtements',
          prixAchat: 8,
          prixReel: 25.5,
          fraisReels: 3.7,
          plateforme: 'Vinted',
        ),
      ]);
      final lignes = csv.split('\n');
      expect(lignes.length, 2);
      expect(lignes[0], enteteCsvVentes);
      // Marge = 25,50 − 8 − 3,70 = 13,80.
      expect(
        lignes[1],
        '"Veste en jean";"Vêtements";01/12/2026;8,00;10/12/2026;'
        '25,50;3,70;"Vinted";13,80',
      );
    });

    test('les guillemets dans les noms sont échappés', () {
      final csv = genererCsvVentes([
        venteTest(
          nom: 'Sac "vintage" cuir',
          categorie: 'Accessoires',
          prixAchat: 5,
          prixReel: 30,
          fraisReels: 0,
          plateforme: 'Leboncoin',
        ),
      ]);
      expect(csv, contains('"Sac ""vintage"" cuir"'));
    });
  });
}
