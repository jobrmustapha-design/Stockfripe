import 'dart:convert';
import 'dart:typed_data';

/// Photos d'article (étapes 11 et 15) : logique pure de classification
/// et d'encodage de la valeur stockée dans `Articles.photoPath`.
///
/// Formes qui coexistent sans migration de schéma :
/// - mobile : chemin de fichier local (copie dans les documents de l'app) ;
/// - web : data URL base64 (`data:image/jpeg;base64,...`), persistée
///   dans la base Drift (aucun accès fichier sur le web) ;
/// - multi-photos (V6, jusqu'à [nombrePhotosMax]) : liste JSON de
///   chemins/data URLs. Une seule photo reste stockée en valeur brute
///   (ancien format), donc les anciennes données et la sauvegarde JSON
///   restent lisibles telles quelles. La première photo est la
///   couverture affichée dans le stock.

/// Forme de la valeur `photoPath`.
enum TypePhotoArticle { aucune, dataUrl, cheminFichier }

/// Préfixe des photos stockées en base64 (web).
const prefixeDataUrlPhoto = 'data:image/';

/// Classe une valeur `photoPath` (null/vide = pas de photo).
TypePhotoArticle classifierPhoto(String? photoPath) {
  final valeur = photoPath?.trim() ?? '';
  if (valeur.isEmpty) return TypePhotoArticle.aucune;
  if (valeur.startsWith(prefixeDataUrlPhoto) && valeur.contains(';base64,')) {
    return TypePhotoArticle.dataUrl;
  }
  return TypePhotoArticle.cheminFichier;
}

/// Octets d'une data URL photo, ou null si illisible.
Uint8List? octetsDepuisDataUrl(String? photoPath) {
  if (classifierPhoto(photoPath) != TypePhotoArticle.dataUrl) return null;
  final base64Part = photoPath!.split(';base64,').last.trim();
  try {
    return base64Decode(base64Part);
  } on FormatException {
    return null;
  }
}

/// Data URL JPEG pour stocker une photo en base (web).
String dataUrlDepuisOctets(Uint8List octets) =>
    'data:image/jpeg;base64,${base64Encode(octets)}';

/// Nombre maximal de photos par article (V6).
const nombrePhotosMax = 4;

/// Décode la valeur `photoPath` en liste de photos (0 à
/// [nombrePhotosMax]). Lecture tolérante : null/vide = aucune photo,
/// valeur brute = une photo (ancien format), liste JSON = multi-photos,
/// JSON illisible = traité comme un chemin unique.
List<String> decoderPhotos(String? photoPath) {
  final valeur = photoPath?.trim() ?? '';
  if (valeur.isEmpty) return const [];
  if (valeur.startsWith('[')) {
    try {
      final decode = jsonDecode(valeur);
      if (decode is List) {
        return [
          for (final e in decode)
            if (e is String && e.trim().isNotEmpty) e.trim(),
        ].take(nombrePhotosMax).toList();
      }
    } catch (_) {
      // JSON illisible : repli valeur brute ci-dessous.
    }
  }
  return [valeur];
}

/// Encode une liste de photos pour `photoPath` : null si vide, valeur
/// brute si une seule photo (compatibilité ancien format/sauvegarde),
/// liste JSON au-delà. Plafond [nombrePhotosMax], doublons retirés.
String? encoderPhotos(List<String> photos) {
  final vues = <String>{};
  final propres = <String>[];
  for (final photo in photos) {
    final propre = photo.trim();
    if (propre.isEmpty || !vues.add(propre)) continue;
    propres.add(propre);
    if (propres.length >= nombrePhotosMax) break;
  }
  if (propres.isEmpty) return null;
  if (propres.length == 1) return propres.first;
  return jsonEncode(propres);
}

/// Photo de couverture (première de la liste), ou null.
String? photoCouverture(String? photoPath) {
  final photos = decoderPhotos(photoPath);
  return photos.isEmpty ? null : photos.first;
}

/// Ajoute une photo si la place le permet ; retourne la nouvelle liste
/// (inchangée si plafond atteint ou doublon).
List<String> ajouterPhoto(List<String> photos, String photo) {
  final propre = photo.trim();
  if (propre.isEmpty ||
      photos.length >= nombrePhotosMax ||
      photos.contains(propre)) {
    return List.of(photos);
  }
  return [...photos, propre];
}

/// Retire la photo à l'index donné ; retourne la nouvelle liste
/// (inchangée si l'index est hors bornes).
List<String> retirerPhoto(List<String> photos, int index) {
  if (index < 0 || index >= photos.length) return List.of(photos);
  return [...photos]..removeAt(index);
}
