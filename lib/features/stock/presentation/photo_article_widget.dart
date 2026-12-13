import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../application/photo_stockage.dart';
import '../domain/photo_article.dart';

/// Affiche la photo d'un article (fichier local ou data URL web),
/// avec repli sur une pastille neutre si absente ou illisible (le logo de
/// l'app comme repli faisait croire que tous les articles avaient la
/// même photo).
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
      return _PhotoAbsente(
        taille: taille,
        rayon: rayon,
        libelle: 'Pas de photo',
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
        errorBuilder: (context, erreur, pile) => _PhotoAbsente(
          taille: taille,
          rayon: rayon,
          libelle: 'Photo illisible',
        ),
      ),
    );
  }
}

/// Repli neutre : pastille teintée avec une icône « image », qui se lit
/// d'un coup d'œil comme « pas de photo » (et non comme une vraie photo).
class _PhotoAbsente extends StatelessWidget {
  const _PhotoAbsente({
    required this.taille,
    required this.rayon,
    required this.libelle,
  });

  final double taille;
  final double rayon;
  final String libelle;

  @override
  Widget build(BuildContext context) {
    final schema = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: libelle,
      excludeSemantics: true,
      child: Container(
        width: taille,
        height: taille,
        decoration: BoxDecoration(
          color: schema.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(rayon),
          border: Border.all(color: schema.outlineVariant),
        ),
        child: Icon(
          Icons.image_outlined,
          size: taille * 0.45,
          color: schema.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
