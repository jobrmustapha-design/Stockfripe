import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/abonnement/application/faux_service_abonnement.dart';
import 'package:stockfripe/features/abonnement/domain/abonnement.dart';
import 'package:stockfripe/features/calcul/domain/calcul_marge.dart';
import 'package:stockfripe/features/compte/application/compte_providers.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde.dart';

void main() {
  group('sauvegarde JSON', () {
    final article = Article(
      id: 7,
      nom: 'Veste en jean',
      categorie: 'Vêtements',
      dateAchat: DateTime(2026, 11, 2),
      prixAchat: 12.5,
      lieuAchat: 'Brocante',
      statut: 'vendu',
      prixVenteVise: 35,
      fraisEnvoiEstime: 0,
      autresFrais: 1,
      plateforme: 'Vinted',
      photoPath: 'data:image/jpeg;base64,abc',
      creeLe: DateTime(2026, 11, 2, 10),
    );
    final vente = Vente(
      id: 3,
      articleId: 7,
      prixReel: 32,
      dateVente: DateTime(2026, 12, 5),
      fraisReels: 2,
      plateforme: 'Vinted',
    );

    test('aller-retour complet sans perte', () {
      final json = encoderSauvegarde(
        articles: [article],
        ventes: [vente],
        profilsFrais: const [
          ProfilFrais(plateforme: 'Vinted', pourcentage: 0.05, fixe: 0.7),
        ],
        preferences: const {
          'compte_nom_boutique': 'Fripe de Léa',
          'objectif_mensuel': 300,
        },
        maintenant: DateTime(2026, 12, 12),
      );
      final relue = decoderSauvegarde(json);
      expect(relue.articles.single.nom, 'Veste en jean');
      expect(relue.articles.single.prixAchat, 12.5);
      expect(relue.articles.single.photoPath, 'data:image/jpeg;base64,abc');
      expect(relue.ventes.single.prixReel, 32);
      expect(relue.ventes.single.articleId, 7);
      expect(relue.profilsFrais.single.pourcentage, 0.05);
      expect(relue.preferences['compte_nom_boutique'], 'Fripe de Léa');
      expect(relue.resume, contains('1 article'));
    });

    test('rejette un texte qui n’est pas une sauvegarde', () {
      expect(
        () => decoderSauvegarde('bonjour'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => decoderSauvegarde('{"application":"Autre","version":1}'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => decoderSauvegarde(
          '{"application":"StockFripe","version":99}',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejette une vente orpheline', () {
      final json = encoderSauvegarde(
        articles: const [],
        ventes: [vente],
        profilsFrais: const [],
        preferences: const {},
        maintenant: DateTime(2026, 12, 12),
      );
      expect(() => decoderSauvegarde(json), throwsA(isA<FormatException>()));
    });
  });

  group('usageAbonnement', () {
    test('gratuit : progression, places restantes, approche, plafond', () {
      final debut = usageAbonnement(premium: false, articlesActifs: 5);
      expect(debut.progression, 0.25);
      expect(debut.placesRestantes, 15);
      expect(debut.approche, isFalse);
      expect(debut.plafondAtteint, isFalse);

      final proche = usageAbonnement(premium: false, articlesActifs: 17);
      expect(proche.approche, isTrue);
      expect(proche.placesRestantes, 3);

      final plein = usageAbonnement(premium: false, articlesActifs: 20);
      expect(plein.plafondAtteint, isTrue);
      expect(plein.placesRestantes, 0);
    });

    test('premium : illimité', () {
      final usage = usageAbonnement(premium: true, articlesActifs: 500);
      expect(usage.placesRestantes, isNull);
      expect(usage.plafondAtteint, isFalse);
      expect(usage.progression, 0);
    });
  });

  group('détails abonnement (faux fournisseur)', () {
    test('achat annuel : produit, dates et essai persistés', () async {
      SharedPreferences.setMockInitialValues({});
      final service = FauxServiceAbonnement(
        await SharedPreferences.getInstance(),
      );
      expect(await service.details(), isNull);
      await service.acheter('premium_annuel');
      final details = await service.details();
      expect(details, isNotNull);
      expect(details!.produitId, 'premium_annuel');
      expect(details.dateDebut, isNotNull);
      expect(details.dateRenouvellement!.year,
          details.dateDebut!.year + 1);
      expect(details.enEssai, isTrue);
    });
  });

  group('initialesBoutique', () {
    test('deux mots, un mot, vide', () {
      expect(initialesBoutique('Fripe de Léa'), 'FD');
      expect(initialesBoutique('lea'), 'L');
      expect(initialesBoutique(''), 'SF');
      expect(initialesBoutique('  '), 'SF');
    });
  });
}
