import 'dart:convert';
import 'dart:typed_data';

/// Photo d'article (étape 11) : logique pure de classification de la
/// valeur stockée dans `Articles.photoPath`.
///
/// Deux formes coexistent sans migration de schéma :
/// - mobile : chemin de fichier local (copie dans les documents de l'app) ;
/// - web : data URL base64 (`data:image/jpeg;base64,...`), persistée
///   dans la base Drift (aucun accès fichier sur le web).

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
