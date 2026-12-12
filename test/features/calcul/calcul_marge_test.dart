import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/calcul/domain/calcul_marge.dart';

void main() {
  const profilSans = ProfilFrais(plateforme: 'Test', pourcentage: 0, fixe: 0);
  const profilAvec = ProfilFrais(
    plateforme: 'Test',
    pourcentage: 0.10,
    fixe: 0.70,
  );

  group('calculerMarge', () {
    test('sans aucun frais : marge = vente − achat', () {
      final r = calculerMarge(const EntreeCalcul(
        prixAchat: 10,
        prixVente: 25,
        fraisEnvoi: 0,
        autresFrais: 0,
        profil: profilSans,
      ));
      expect(r.margeNette, closeTo(15, 0.001));
      expect(r.margePourcent, closeTo(60, 0.001));
      expect(r.retourSurInvestissement, closeTo(150, 0.001));
      expect(r.totalFrais, 0);
    });

    test('avec frais de plateforme, envoi et autres', () {
      // Vente 30 € : frais plateforme = 10 % × 30 + 0,70 = 3,70 €
      // Total frais = 3,70 + 3 + 2 = 8,70 € ; marge = 30 − 12 − 8,70 = 9,30 €
      final r = calculerMarge(const EntreeCalcul(
        prixAchat: 12,
        prixVente: 30,
        fraisEnvoi: 3,
        autresFrais: 2,
        profil: profilAvec,
      ));
      expect(r.fraisPlateforme, closeTo(3.70, 0.001));
      expect(r.totalFrais, closeTo(8.70, 0.001));
      expect(r.margeNette, closeTo(9.30, 0.001));
      expect(r.margePourcent, closeTo(31, 0.01));
      // Engagé = 12 + 3 + 2 = 17 € ; ROI = 9,30 / 17 ≈ 54,7 %
      expect(r.retourSurInvestissement, closeTo(54.7, 0.1));
    });

    test('marge négative quand les frais dépassent le bénéfice', () {
      final r = calculerMarge(const EntreeCalcul(
        prixAchat: 20,
        prixVente: 22,
        fraisEnvoi: 5,
        autresFrais: 0,
        profil: profilAvec, // 2,20 + 0,70 = 2,90 € de frais plateforme
      ));
      expect(r.margeNette, lessThan(0));
    });

    test('prix de vente nul : pas de marge % ni division par zéro', () {
      final r = calculerMarge(const EntreeCalcul(
        prixAchat: 10,
        prixVente: 0,
        fraisEnvoi: 0,
        autresFrais: 0,
        profil: profilSans,
      ));
      expect(r.margePourcent, isNull);
      expect(r.margeNette, -10);
    });

    test('rien engagé : ROI null', () {
      final r = calculerMarge(const EntreeCalcul(
        prixAchat: 0,
        prixVente: 0,
        fraisEnvoi: 0,
        autresFrais: 0,
        profil: profilSans,
      ));
      expect(r.retourSurInvestissement, isNull);
      expect(r.margeNette, 0);
    });

    test('article gratuit : ROI calculé sur les frais engagés seuls', () {
      final r = calculerMarge(const EntreeCalcul(
        prixAchat: 0,
        prixVente: 10,
        fraisEnvoi: 2,
        autresFrais: 0,
        profil: profilSans,
      ));
      expect(r.margeNette, 8);
      expect(r.retourSurInvestissement, closeTo(400, 0.001));
    });
  });

  group('parseMontant', () {
    test('accepte la virgule française', () {
      expect(parseMontant('12,50'), 12.50);
    });

    test('accepte le point', () {
      expect(parseMontant('12.50'), 12.50);
    });

    test('ignore espaces, insécables et symbole euro', () {
      expect(parseMontant(' 1 250,99 € '), 1250.99);
    });

    test('vide ou invalide renvoie null', () {
      expect(parseMontant(''), isNull);
      expect(parseMontant('   '), isNull);
      expect(parseMontant('abc'), isNull);
    });
  });
}
