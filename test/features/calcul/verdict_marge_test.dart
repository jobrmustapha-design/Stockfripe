import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/calcul/domain/verdict_marge.dart';

void main() {
  group('verdict de la marge', () {
    test('une marge négative est à perte, quel que soit le pourcentage', () {
      expect(
        verdictMarge(margeNette: -0.01, margePourcent: -1),
        VerdictMarge.perte,
      );
      expect(
        verdictMarge(margeNette: -5, margePourcent: null),
        VerdictMarge.perte,
      );
    });

    test('zéro ou sans prix de vente : marge faible', () {
      expect(
        verdictMarge(margeNette: 0, margePourcent: 0),
        VerdictMarge.faible,
      );
      expect(
        verdictMarge(margeNette: 0, margePourcent: null),
        VerdictMarge.faible,
      );
    });

    test('seuils : 15 % = correcte, 30 % = bonne (bornes incluses)', () {
      expect(
        verdictMarge(margeNette: 1, margePourcent: 14.99),
        VerdictMarge.faible,
      );
      expect(
        verdictMarge(margeNette: 1, margePourcent: 15),
        VerdictMarge.correcte,
      );
      expect(
        verdictMarge(margeNette: 1, margePourcent: 29.99),
        VerdictMarge.correcte,
      );
      expect(
        verdictMarge(margeNette: 1, margePourcent: 30),
        VerdictMarge.bonne,
      );
      expect(
        verdictMarge(margeNette: 15, margePourcent: 60),
        VerdictMarge.bonne,
      );
    });

    test('chaque verdict a un libellé lisible', () {
      expect(VerdictMarge.values.map((v) => v.libelle).toList(), [
        'À perte',
        'Marge faible',
        'Marge correcte',
        'Bonne marge',
      ]);
    });
  });
}
