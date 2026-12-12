import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/brocante/domain/session_brocante.dart';

SessionBrocante session({double budget = 100}) => SessionBrocante(
      budget: budget,
      lieu: 'Vide-grenier de Lyon',
      debut: DateTime(2026, 12, 12, 8),
      achats: const [
        AchatBrocante(
          nom: 'Veste',
          categorie: 'Vêtements',
          prixAchat: 8,
          prixVenteEstime: 25,
        ),
        AchatBrocante(
          nom: 'Lampe',
          categorie: 'Maison',
          prixAchat: 12,
          prixVenteEstime: 0,
        ),
      ],
    );

void main() {
  group('SessionBrocante', () {
    test('totaux : dépense, restant, marge potentielle', () {
      final s = session();
      expect(s.nombreArticles, 2);
      expect(s.depense, 20);
      expect(s.budgetRestant, 80);
      expect(s.budgetDepasse, isFalse);
      expect(s.margePotentielleTotale, 17);
      expect(s.margePotentiellePourcent, closeTo(85, 0.01));
    });

    test('budget dépassé', () {
      final s = session(budget: 15);
      expect(s.budgetRestant, -5);
      expect(s.budgetDepasse, isTrue);
    });

    test('sans budget : restant null, jamais dépassé', () {
      final s = session(budget: 0);
      expect(s.budgetRestant, isNull);
      expect(s.budgetDepasse, isFalse);
    });

    test('ajout d’achat immuable', () {
      final s = session().avecAchat(
        const AchatBrocante(
          nom: 'Sac',
          categorie: 'Accessoires',
          prixAchat: 5,
          prixVenteEstime: 20,
        ),
      );
      expect(s.nombreArticles, 3);
      expect(s.depense, 25);
      expect(session().nombreArticles, 2);
    });

    test('persistance JSON aller-retour', () {
      final s = session();
      final relue = SessionBrocante.depuisJson(s.versJson());
      expect(relue, isNotNull);
      expect(relue!.budget, s.budget);
      expect(relue.lieu, s.lieu);
      expect(relue.debut, s.debut);
      expect(relue.achats, hasLength(2));
      expect(relue.achats.first.nom, 'Veste');
      expect(relue.depense, s.depense);
    });

    test('JSON invalide = null', () {
      expect(SessionBrocante.depuisJson(const {}), isNull);
    });
  });
}
