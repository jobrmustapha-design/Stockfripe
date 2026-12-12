import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/photo_article.dart';

/// Mobile/desktop : copie la photo compressée dans le dossier
/// documents de l'application (`photos/`) et renvoie son chemin,
/// stocké dans `photoPath`. La photo survit aux redémarrages et
/// reste 100 % locale.
Future<String?> enregistrerPhotoArticle(Uint8List octets) async {
  final documents = await getApplicationDocumentsDirectory();
  final dossier = Directory(p.join(documents.path, 'photos'));
  if (!await dossier.exists()) {
    await dossier.create(recursive: true);
  }
  final nom =
      'photo_${DateTime.now().microsecondsSinceEpoch}_${octets.length}.jpg';
  final fichier = File(p.join(dossier.path, nom));
  await fichier.writeAsBytes(octets, flush: true);
  return fichier.path;
}

/// Supprime le fichier photo local (remplacement/suppression d'article).
/// Ignore les data URLs et les fichiers déjà absents.
Future<void> supprimerPhotoArticle(String? photoPath) async {
  // Multi-photos V6 : chaque fichier local de la liste est nettoyé.
  for (final photo in decoderPhotos(photoPath)) {
    if (classifierPhoto(photo) != TypePhotoArticle.cheminFichier) continue;
    try {
      final fichier = File(photo);
      if (await fichier.exists()) await fichier.delete();
    } catch (_) {
      // Nettoyage best-effort : ne jamais bloquer l'utilisateur.
    }
  }
}

/// Fournisseur d'image depuis un fichier local.
ImageProvider? fournisseurImageFichier(String chemin) =>
    FileImage(File(chemin));
