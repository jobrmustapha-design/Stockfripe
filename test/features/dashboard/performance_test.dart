import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/dashboard/domain/performance.dart';

/// Vente de test : prix de vente [v], achat [a], frais [f] à la date [d].
LigneVente vente(DateTime d, double v, double a, [double f = 0]) =>
    LigneVente(date: d, prixVente: v, coutAchat: a, frais: f);

void main() {
  // Jeudi 12 mars 2026.
  final maintenant = DateTime(2026, 3, 12, 15, 30);

  group('résumé d’une période', () {
    test('totaux, marge nette, ROI et panier moyen', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2026, 3, 2), 45, 20, 5), // marge 20
          vente(DateTime(2026, 3, 10), 30, 10, 2), // marge 18
        ],
        Periode.mois,
        maintenant,
      );
      final c = perf.courant;
      expect(c.nombreVentes, 2);
      expect(c.chiffreAffaires, closeTo(75, 1e-9));
      expect(c.coutAchats, closeTo(30, 1e-9));
      expect(c.frais, closeTo(7, 1e-9));
      expect(c.benefice, closeTo(38, 1e-9));
      expect(c.margeNette, closeTo(38 / 75, 1e-9));
      expect(c.roi, closeTo(38 / 30, 1e-9));
      expect(c.panierMoyen, closeTo(37.5, 1e-9));
    });

    test(
      'sans vente : zéros et ratios inconnus (jamais de division par 0)',
      () {
        final perf = calculerPerformance(const [], Periode.mois, maintenant);
        expect(perf.courant.nombreVentes, 0);
        expect(perf.courant.benefice, 0);
        expect(perf.courant.margeNette, isNull);
        expect(perf.courant.roi, isNull);
        expect(perf.courant.panierMoyen, isNull);
      },
    );

    test('une vente à perte donne un bénéfice et une marge négatifs', () {
      final perf = calculerPerformance(
        [vente(DateTime(2026, 3, 5), 10, 15, 1)],
        Periode.mois,
        maintenant,
      );
      expect(perf.courant.benefice, closeTo(-6, 1e-9));
      expect(perf.courant.margeNette, lessThan(0));
    });

    test('les ventes du jour sont incluses, les ventes futures exclues', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2026, 3, 12, 23, 59), 10, 5), // aujourd'hui
          vente(DateTime(2026, 3, 13), 99, 1), // demain : ignorée
        ],
        Periode.mois,
        maintenant,
      );
      expect(perf.courant.nombreVentes, 1);
    });
  });

  group('fenêtres de période', () {
    test('mois : 1er mars → fin du 12 mars ; précédent : 1er → 12 février', () {
      final courante = fenetreCourante(Periode.mois, maintenant);
      expect(courante.debut, DateTime(2026, 3, 1));
      expect(courante.finExclue, DateTime(2026, 3, 13));
      final avant = fenetrePrecedente(Periode.mois, maintenant)!;
      expect(avant.debut, DateTime(2026, 2, 1));
      expect(avant.finExclue, DateTime(2026, 2, 13));
    });

    test('en janvier, le mois précédent est décembre de l’année d’avant', () {
      final janvier = DateTime(2026, 1, 20);
      final avant = fenetrePrecedente(Periode.mois, janvier)!;
      expect(avant.debut, DateTime(2025, 12, 1));
      // 20 jours écoulés en janvier → 1er au 20 décembre inclus.
      expect(avant.finExclue, DateTime(2025, 12, 21));
    });

    test('3 mois : janvier → mars ; précédent : octobre → décembre', () {
      final courante = fenetreCourante(Periode.troisMois, maintenant);
      expect(courante.debut, DateTime(2026, 1, 1));
      final avant = fenetrePrecedente(Periode.troisMois, maintenant)!;
      expect(avant.debut, DateTime(2025, 10, 1));
      expect(avant.finExclue.isAfter(courante.debut), isFalse);
    });

    test('année : 1er janvier ; précédent : année précédente', () {
      expect(
        fenetreCourante(Periode.annee, maintenant).debut,
        DateTime(2026, 1, 1),
      );
      expect(
        fenetrePrecedente(Periode.annee, maintenant)!.debut,
        DateTime(2025, 1, 1),
      );
    });

    test('« tout » n’a pas de période précédente', () {
      expect(fenetrePrecedente(Periode.tout, maintenant), isNull);
      final perf = calculerPerformance(
        [vente(DateTime(2025, 6, 1), 10, 5)],
        Periode.tout,
        maintenant,
      );
      expect(perf.precedent, isNull);
      expect(perf.variationBenefice, isNull);
    });

    test('le précédent ne dépasse jamais le début de la période courante', () {
      // 31 mars : 31 jours écoulés, février n'en a que 28.
      final fin = DateTime(2026, 3, 31);
      final avant = fenetrePrecedente(Periode.mois, fin)!;
      expect(avant.finExclue, DateTime(2026, 3, 1));
    });
  });

  group('comparaison à la période précédente', () {
    test('compare à durée écoulée égale, pas au mois complet', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2026, 3, 5), 40, 20), // courant : marge 20
          vente(DateTime(2026, 2, 8), 30, 20), // précédent (≤ 12) : marge 10
          vente(DateTime(2026, 2, 25), 500, 1), // février après le 12 : ignorée
        ],
        Periode.mois,
        maintenant,
      );
      expect(perf.precedent!.nombreVentes, 1);
      expect(perf.precedent!.benefice, closeTo(10, 1e-9));
      final v = perf.variationBenefice!;
      expect(v.ecart, closeTo(10, 1e-9));
      expect(v.ratio, closeTo(1, 1e-9)); // +100 %
      expect(v.sens, SensVariation.hausse);
    });

    test('précédent à zéro : écart connu mais pas de ratio', () {
      final v = calculerVariation(50, 0)!;
      expect(v.ecart, 50);
      expect(v.ratio, isNull);
    });

    test('mesure inconnue : pas de variation', () {
      expect(calculerVariation(null, 10), isNull);
      expect(calculerVariation(10, null), isNull);
    });

    test('les frais ont leur propre variation', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2026, 3, 5), 40, 20, 6),
          vente(DateTime(2026, 2, 8), 30, 20, 3),
        ],
        Periode.mois,
        maintenant,
      );
      expect(perf.variationFrais!.ecart, closeTo(3, 1e-9));
      expect(perf.variationFrais!.ratio, closeTo(1, 1e-9));
    });

    test('baisse et stabilité', () {
      expect(calculerVariation(8, 10)!.sens, SensVariation.baisse);
      expect(calculerVariation(10, 10.001)!.sens, SensVariation.stable);
    });
  });

  group('séries des mini-graphiques', () {
    test('mois : une valeur par jour écoulé, la somme égale le total', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2026, 3, 1), 20, 10), // marge 10
          vente(DateTime(2026, 3, 12), 30, 10), // marge 20
        ],
        Periode.mois,
        maintenant,
      );
      expect(perf.serieBenefice, hasLength(12));
      expect(perf.serieBenefice.first, closeTo(10, 1e-9));
      expect(perf.serieBenefice.last, closeTo(20, 1e-9));
      final somme = perf.serieBenefice.fold<double>(0, (t, v) => t + v);
      expect(somme, closeTo(perf.courant.benefice, 1e-9));
      expect(perf.serieVentes.fold<double>(0, (t, v) => t + v), 2);
    });

    test('année : une valeur par mois écoulé', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2026, 1, 15), 10, 5),
          vente(DateTime(2026, 3, 2), 8, 2),
        ],
        Periode.annee,
        maintenant,
      );
      expect(perf.serieChiffreAffaires, hasLength(3));
      expect(perf.serieChiffreAffaires, [10, 0, 8]);
    });

    test('« tout » démarre au premier mois avec une vente', () {
      final perf = calculerPerformance(
        [
          vente(DateTime(2025, 11, 20), 10, 5),
          vente(DateTime(2026, 3, 2), 8, 2),
        ],
        Periode.tout,
        maintenant,
      );
      // nov. 2025 → mars 2026 = 5 mois.
      expect(perf.serieBenefice, hasLength(5));
      expect(perf.courant.nombreVentes, 2);
    });

    test('« tout » sans vente : séries vides', () {
      final perf = calculerPerformance(const [], Periode.tout, maintenant);
      expect(perf.serieBenefice, isEmpty);
      expect(perf.courant.nombreVentes, 0);
    });
  });
}
