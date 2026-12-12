import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/calcul/domain/calcul_marge.dart';
import 'package:stockfripe/features/calcul/domain/prix_plancher.dart';

void main() {
  const profil = ProfilFrais(plateforme: 'Vinted', pourcentage: 0.10, fixe: 1);

  group('cotisations', () {
    test('micro-BIC 12,3 % du prix de vente', () {
      expect(cotisationsEstimees(100, 0.123), closeTo(12.3, 0.001));
      expect(
        margeApresCotisations(
          margeNette: 40,
          prixVente: 100,
          tauxCotisations: 0.123,
        ),
        closeTo(27.7, 0.001),
      );
    });

    test('particulier : taux nul', () {
      expect(StatutCotisations.particulier.tauxDefaut, 0);
      expect(StatutCotisations.microBic.tauxDefaut, 0.123);
    });
  });

  group('prix plancher', () {
    test('cible en euros, avec frais et cotisations', () {
      // (10 + 1 + 2 + 0 + 5) / (1 - 0,10 - 0,123) = 18 / 0,777
      final plancher = prixPlancher(
        prixAchat: 10,
        fraisEnvoi: 2,
        autresFrais: 0,
        profil: profil,
        tauxCotisations: 0.123,
        cible: const CibleMarge.montant(5),
      );
      expect(plancher, closeTo(18 / 0.777, 0.001));
      // Vérification par le calcul direct : marge après cotisations = 5.
      final r = calculerMarge(
        EntreeCalcul(
          prixAchat: 10,
          prixVente: plancher!,
          fraisEnvoi: 2,
          autresFrais: 0,
          profil: profil,
        ),
      );
      expect(
        margeApresCotisations(
          margeNette: r.margeNette,
          prixVente: plancher,
          tauxCotisations: 0.123,
        ),
        closeTo(5, 0.001),
      );
    });

    test('cible en pourcentage du prix de vente', () {
      final plancher = prixPlancher(
        prixAchat: 10,
        fraisEnvoi: 0,
        autresFrais: 0,
        profil: const ProfilFrais(plateforme: 'X', pourcentage: 0, fixe: 0),
        tauxCotisations: 0,
        cible: const CibleMarge.pourcentage(0.5),
      );
      expect(plancher, closeTo(20, 0.001));
    });

    test('impossible si les taux cumulés atteignent 100 %', () {
      expect(
        prixPlancher(
          prixAchat: 10,
          fraisEnvoi: 0,
          autresFrais: 0,
          profil: const ProfilFrais(
            plateforme: 'X',
            pourcentage: 0.95,
            fixe: 0,
          ),
          tauxCotisations: 0.123,
          cible: const CibleMarge.montant(0),
        ),
        isNull,
      );
    });
  });

  group('prix d’achat maximum', () {
    test('inverse du prix plancher', () {
      final max = prixAchatMaximum(
        prixVenteVise: 50,
        fraisEnvoi: 2,
        autresFrais: 0,
        profil: profil,
        tauxCotisations: 0.123,
        cible: const CibleMarge.montant(10),
      );
      // 50 - (5 + 1) - 2 - 6,15 - 10 = 25,85
      expect(max, closeTo(25.85, 0.001));
    });
  });

  group('simulateur d’offre', () {
    test('offre suffisante : accepter', () {
      final r = simulerOffre(
        offre: 40,
        prixAchat: 10,
        fraisEnvoi: 0,
        autresFrais: 0,
        profil: const ProfilFrais(plateforme: 'X', pourcentage: 0, fixe: 0),
        tauxCotisations: 0,
        cible: const CibleMarge.montant(10),
      );
      expect(r.margeApresCotisations, closeTo(30, 0.001));
      expect(r.cibleAtteinte, isTrue);
    });

    test('offre trop basse : contre-proposition = prix plancher', () {
      final r = simulerOffre(
        offre: 15,
        prixAchat: 10,
        fraisEnvoi: 0,
        autresFrais: 0,
        profil: const ProfilFrais(plateforme: 'X', pourcentage: 0, fixe: 0),
        tauxCotisations: 0,
        cible: const CibleMarge.montant(10),
      );
      expect(r.cibleAtteinte, isFalse);
      expect(r.contreProposition, closeTo(20, 0.001));
    });
  });
}
