import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/photo_article.dart';

/// Web : pas de système de fichiers, la photo (compressée par le
/// sélecteur) est stockée en data URL base64 dans `photoPath`, donc
/// persistée dans la base Drift du navigateur.
Future<String?> enregistrerPhotoArticle(Uint8List octets) async =>
    dataUrlDepuisOctets(octets);

/// Rien à nettoyer : la photo vit dans la base.
Future<void> supprimerPhotoArticle(String? photoPath) async {}

/// Pas de fichier local sur le web.
ImageProvider? fournisseurImageFichier(String chemin) => null;
