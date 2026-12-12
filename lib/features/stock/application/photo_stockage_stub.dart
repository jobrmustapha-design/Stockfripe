import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/photo_article.dart';

/// Repli (plateforme inconnue) : photo en data URL base64, comme le web.
Future<String?> enregistrerPhotoArticle(Uint8List octets) async =>
    dataUrlDepuisOctets(octets);

/// Rien à nettoyer : la photo vit dans la base.
Future<void> supprimerPhotoArticle(String? photoPath) async {}

/// Pas de fichier local sur cette plateforme.
ImageProvider? fournisseurImageFichier(String chemin) => null;
