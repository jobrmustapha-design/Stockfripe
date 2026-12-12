import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/stock/domain/photo_article.dart';

void main() {
  group('classifierPhoto', () {
    test('null et vide = aucune photo', () {
      expect(classifierPhoto(null), TypePhotoArticle.aucune);
      expect(classifierPhoto(''), TypePhotoArticle.aucune);
      expect(classifierPhoto('   '), TypePhotoArticle.aucune);
    });

    test('data URL base64 reconnue (web)', () {
      expect(
        classifierPhoto('data:image/jpeg;base64,/9j/abc'),
        TypePhotoArticle.dataUrl,
      );
    });

    test('chemin de fichier reconnu (mobile)', () {
      expect(
        classifierPhoto('/data/user/0/app/photos/photo_1.jpg'),
        TypePhotoArticle.cheminFichier,
      );
    });
  });

  group('data URL aller-retour', () {
    test('octets -> data URL -> octets identiques', () {
      final octets = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]);
      final url = dataUrlDepuisOctets(octets);
      expect(url, startsWith('data:image/jpeg;base64,'));
      expect(octetsDepuisDataUrl(url), octets);
    });

    test('data URL illisible = null', () {
      expect(octetsDepuisDataUrl('data:image/jpeg;base64,!!!'), isNull);
      expect(octetsDepuisDataUrl('/chemin/photo.jpg'), isNull);
      expect(octetsDepuisDataUrl(null), isNull);
    });
  });
}
