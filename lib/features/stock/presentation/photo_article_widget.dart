import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../application/photo_stockage.dart';
import '../domain/photo_article.dart';

/// Affiche la photo d'un article (fichier local ou data URL web),
/// avec repli sur le logo de marque si absente ou illisible.
class PhotoArticle extends StatelessWidget {
  const PhotoArticle({
    super.key,
    required this.photoPath,
    this.taille = 56,
    this.rayon = AppTokens.rayonM,
  });

  final String? photoPath;
  final double taille;
  final double rayon;

  @override
  Widget build(BuildContext context) {
    final couverture = photoCouverture(photoPath);
    final type = classifierPhoto(couverture);
    ImageProvider? fournisseur;
    if (type == TypePhotoArticle.dataUrl) {
      final octets = octetsDepuisDataUrl(couverture);
      if (octets != null) fournisseur = MemoryImage(octets);
    } else if (type == TypePhotoArticle.cheminFichier) {
      fournisseur = fournisseurImageFichier(couverture!);
    }
    final bord = BorderRadius.circular(rayon);
    if (fournisseur == null) {
      return ClipRRect(
        borderRadius: bord,
        child: Image.asset(
          'assets/icon/app_icon.png',
          width: taille,
          height: taille,
          fit: BoxFit.cover,
          semanticLabel: 'Pas de photo',
        ),
      );
    }
    return ClipRRect(
      borderRadius: bord,
      child: Image(
        image: fournisseur,
        width: taille,
        height: taille,
        fit: BoxFit.cover,
        semanticLabel: 'Photo de l’article',
        errorBuilder: (context, erreur, pile) => Image.asset(
          'assets/icon/app_icon.png',
          width: taille,
          height: taille,
          fit: BoxFit.cover,
          semanticLabel: 'Photo illisible',
        ),
      ),
    );
  }
}
