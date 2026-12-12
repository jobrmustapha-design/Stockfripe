import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/annonces/domain/generateur_annonce.dart';
import 'package:stockfripe/features/calcul/domain/calcul_envoi.dart';
import 'package:stockfripe/features/stock/domain/code_inventaire.dart';
import 'package:stockfripe/features/stock/domain/photo_article.dart';

Article _article({
  int id = 1,
  String nom = 'Veste en jean',
  String categorie = 'Vêtements',
  double prixAchat = 8,
  double? prixVenteVise = 25,
  String statut = 'en_vente',
}) {
  return Article(
    id: id,
    nom: nom,
    categorie: categorie,
    dateAchat: DateTime(2026, 12, 1),
    prixAchat: prixAchat,
    lieuAchat: '',
    statut: statut,
    prixVenteVise: prixVenteVise,
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: 'Vinted',
    photoPath: null,
    creeLe: DateTime(2026, 12, 1),
  );
}

void main() {
  group('générateur d’annonce (étape 15)', () {
    test('titre borné par la longueur de la plateforme', () {
      final annonce = genererAnnonce(
        nom: 'Veste en jean vintage délavée avec broderie dos très détaillée',
        categorie: 'Vêtements',
        plateforme: 'Leboncoin',
        etat: EtatArticle.bonEtat,
        ton: TonAnnonce.vendeur,
        prixVise: 35,
      );
      expect(annonce.titre.length, lessThanOrEqualTo(50));
      expect(annonce.titre, isNot(endsWith(' ')));
    });

    test('plateforme inconnue = longueur par défaut', () {
      expect(longueurTitreMax('Ma boutique'), longueurTitreDefaut);
      expect(longueurTitreMax('Vinted'), 80);
      expect(longueurTitreMax('eBay'), 140);
    });

    test('description structurée : état honnête, prix, envoi', () {
      final annonce = genererAnnonce(
        nom: 'Console rétro',
        categorie: 'Électronique',
        plateforme: 'eBay',
        etat: EtatArticle.satisfaisant,
        ton: TonAnnonce.simple,
        prixVise: 45.5,
      );
      expect(annonce.description, contains('état satisfaisant'));
      expect(annonce.description, contains('45,50 €'));
      expect(annonce.description, contains('Envoi possible'));
      // Aucune promesse mensongère pour un état satisfaisant.
      expect(annonce.description.toLowerCase(), isNot(contains('comme neuf')));
      expect(annonce.texteComplet, startsWith(annonce.titre));
    });

    test('sans prix ni envoi, les mentions disparaissent', () {
      final annonce = genererAnnonce(
        nom: 'Livre ancien',
        categorie: 'Livres',
        plateforme: 'Vinted',
        etat: EtatArticle.tresBonEtat,
        ton: TonAnnonce.simple,
        envoiPossible: false,
        remiseMainPropre: true,
      );
      expect(annonce.description, isNot(contains('Prix :')));
      expect(annonce.description, isNot(contains('Envoi possible')));
      expect(annonce.description, contains('main propre'));
    });

    test('tons déterministes et distincts, mêmes faits', () {
      AnnonceGeneree pour(TonAnnonce ton) => genererAnnonce(
        nom: 'Sac en cuir',
        categorie: 'Sacs',
        plateforme: 'Vestiaire Collective',
        etat: EtatArticle.tresBonEtat,
        ton: ton,
        prixVise: 60,
      );
      final simple = pour(TonAnnonce.simple);
      final vendeur = pour(TonAnnonce.vendeur);
      final premium = pour(TonAnnonce.premium);
      expect(pour(TonAnnonce.vendeur).titre, vendeur.titre);
      expect(pour(TonAnnonce.vendeur).description, vendeur.description);
      expect({simple.titre, vendeur.titre, premium.titre}.length, 3);
      for (final annonce in [simple, vendeur, premium]) {
        expect(annonce.description, contains('très bon état'));
        expect(annonce.description, contains('60,00 €'));
      }
    });

    test('hashtags sans accents, dédupliqués, bornés', () {
      final hashtags = hashtagsAnnonce(
        nom: 'Veste veste Été',
        categorie: 'Vêtements',
      );
      expect(hashtags, contains('veste'));
      expect(hashtags, contains('ete'));
      expect(hashtags.toSet().length, hashtags.length);
      expect(hashtags.length, lessThanOrEqualTo(8));
      expect(hashtags.every((h) => !h.contains('#')), isTrue);
    });

    test('tronquerTitre coupe au mot, pas au milieu', () {
      expect(tronquerTitre('Un titre assez long ici', 12), 'Un titre');
      expect(tronquerTitre('Court', 80), 'Court');
    });
  });

  group('multi-photos (étape 15)', () {
    test('ancien format : une photo brute reste lisible', () {
      expect(decoderPhotos('/photos/a.jpg'), ['/photos/a.jpg']);
      expect(decoderPhotos('data:image/jpeg;base64,abc'), [
        'data:image/jpeg;base64,abc',
      ]);
      expect(decoderPhotos(null), isEmpty);
      expect(decoderPhotos(''), isEmpty);
      expect(photoCouverture('/photos/a.jpg'), '/photos/a.jpg');
    });

    test('aller-retour 1 photo = valeur brute (sauvegarde compatible)', () {
      expect(encoderPhotos(['/photos/a.jpg']), '/photos/a.jpg');
      expect(encoderPhotos([]), isNull);
      expect(decoderPhotos(encoderPhotos(['/photos/a.jpg'])), [
        '/photos/a.jpg',
      ]);
    });

    test('aller-retour multi-photos en JSON, couverture = première', () {
      final photos = ['/a.jpg', '/b.jpg', 'data:image/jpeg;base64,xyz'];
      final encode = encoderPhotos(photos);
      expect(encode, startsWith('['));
      expect(decoderPhotos(encode), photos);
      expect(photoCouverture(encode), '/a.jpg');
    });

    test('plafond 4, doublons retirés, JSON illisible toléré', () {
      expect(
        encoderPhotos(['/1', '/2', '/3', '/4', '/5']),
        '["/1","/2","/3","/4"]',
      );
      expect(decoderPhotos('["/1","/1","/2"]'), ['/1', '/1', '/2']);
      expect(encoderPhotos(['/1', '/1', '/2']), '["/1","/2"]');
      expect(decoderPhotos('[illisible'), ['[illisible']);
      expect(decoderPhotos('["/1", 42, ""]'), ['/1']);
    });

    test('ajouter/retirer respectent plafond et bornes', () {
      var photos = <String>[];
      for (var i = 1; i <= 5; i++) {
        photos = ajouterPhoto(photos, '/$i.jpg');
      }
      expect(photos.length, nombrePhotosMax);
      expect(ajouterPhoto(photos, '/1.jpg'), photos);
      expect(retirerPhoto(photos, 0), ['/2.jpg', '/3.jpg', '/4.jpg']);
      expect(retirerPhoto(photos, 99), photos);
      expect(retirerPhoto(photos, -1), photos);
    });
  });

  group('codes inventaire (étape 15)', () {
    test('code SF-0001 dérivé de l’id', () {
      expect(codeInventaire(1), 'SF-0001');
      expect(codeInventaire(42), 'SF-0042');
      expect(codeInventaire(12345), 'SF-12345');
    });

    test('id retrouvé depuis les saisies tolérantes', () {
      expect(idDepuisCode('SF-0001'), 1);
      expect(idDepuisCode('sf 42'), 42);
      expect(idDepuisCode('0007'), 7);
      expect(idDepuisCode('veste'), isNull);
      expect(idDepuisCode('SF-'), isNull);
      expect(idDepuisCode('0'), isNull);
    });

    test('recherche par code complet, partiel ou numéro', () {
      expect(rechercheCorrespondAuCode('SF-0001', 1), isTrue);
      expect(rechercheCorrespondAuCode('sf-00', 1), isTrue);
      expect(rechercheCorrespondAuCode('1', 1), isTrue);
      expect(rechercheCorrespondAuCode('SF-0002', 1), isFalse);
      expect(rechercheCorrespondAuCode('veste', 1), isFalse);
      expect(rechercheCorrespondAuCode('', 1), isFalse);
    });

    test('étiquettes : actifs triés par code, prix visé ou achat', () {
      final texte = texteEtiquettes([
        _article(id: 2, nom: 'Console', prixVenteVise: null, prixAchat: 30),
        _article(id: 1),
        _article(id: 3, nom: 'Vendu', statut: 'vendu'),
      ]);
      expect(texte, contains('2 articles'));
      expect(texte.indexOf('SF-0001'), lessThan(texte.indexOf('SF-0002')));
      expect(texte, contains('SF-0001 · Veste en jean · 25,00 €'));
      expect(texte, contains('30,00 € (prix d’achat)'));
      expect(texte, isNot(contains('SF-0003')));
      expect(texteEtiquettes(const []), contains('Aucun article actif'));
    });
  });

  group('calculateur d’envoi (étape 15)', () {
    test('paliers : borne incluse, palier suivant au-delà', () {
      final estimations = estimerEnvoi(
        poidsGrammes: 500,
        type: TypeEnvoi.colis,
      );
      final mondial = estimations.firstWhere(
        (e) => e.transporteur.contains('Mondial Relay'),
      );
      expect(mondial.prix, 4.40);
      expect(mondial.poidsMaxGrammes, 500);
      final auDela = estimerEnvoi(poidsGrammes: 501, type: TypeEnvoi.colis);
      expect(
        auDela.firstWhere((e) => e.transporteur.contains('Mondial')).prix,
        5.40,
      );
    });

    test('estimations triées du moins cher au plus cher', () {
      final estimations = estimerEnvoi(
        poidsGrammes: 1000,
        type: TypeEnvoi.colis,
      );
      expect(estimations.length, 3);
      final prix = [for (final e in estimations) e.prix];
      expect(prix, [...prix]..sort());
    });

    test('lettre et colis ne se mélangent pas, hors grille = vide', () {
      final lettre = estimerEnvoi(poidsGrammes: 100, type: TypeEnvoi.lettre);
      expect(lettre.length, 1);
      expect(lettre.first.transporteur, contains('Lettre'));
      expect(estimerEnvoi(poidsGrammes: 20000, type: TypeEnvoi.colis), isEmpty);
      expect(estimerEnvoi(poidsGrammes: 0, type: TypeEnvoi.colis), isEmpty);
      expect(estimerEnvoi(poidsGrammes: -5, type: TypeEnvoi.lettre), isEmpty);
    });

    test('conversion de poids g/kg tolérante', () {
      expect(poidsEnGrammes('500'), 500);
      expect(poidsEnGrammes('500 g'), 500);
      expect(poidsEnGrammes('0,5 kg'), 500);
      expect(poidsEnGrammes('1.2kg'), 1200);
      expect(poidsEnGrammes(''), isNull);
      expect(poidsEnGrammes('abc'), isNull);
      expect(poidsEnGrammes('0'), isNull);
      expect(poidsEnGrammes('-1 kg'), isNull);
    });

    test('mention indicative présente et explicite', () {
      expect(mentionTarifsIndicatifs, contains('indicatifs'));
      expect(mentionTarifsIndicatifs, contains('vérifiez'));
    });
  });
}
