import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Logo StockFripe (asset PNG 1024, coins arrondis) et titre d'écran
/// de marque : logo + titre, utilisés dans les AppBars des écrans
/// principaux pour une identité cohérente partout.
class LogoMarque extends StatelessWidget {
  const LogoMarque({super.key, this.taille = 36});

  final double taille;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(taille * 0.28),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: taille,
        height: taille,
        fit: BoxFit.cover,
        semanticLabel: 'Logo StockFripe',
      ),
    );
  }
}

/// Titre d'AppBar : logo à gauche, titre de l'écran à droite.
class TitreMarque extends StatelessWidget {
  const TitreMarque(this.titre, {super.key});

  final String titre;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LogoMarque(),
        const SizedBox(width: AppTokens.espaceM),
        Flexible(child: Text(titre, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

/// Pastille circulaire des états vides : icône de marque sur fond
/// pastille, cohérente clair/sombre.
class IconeEtatVide extends StatelessWidget {
  const IconeEtatVide(this.icone, {super.key});

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: sombre
            ? AppTokens.pastilleOngletActifSombre
            : AppTokens.pastilleOngletActifClair,
      ),
      child: Icon(
        icone,
        size: 52,
        color: sombre ? AppTokens.vertMarqueClair : AppTokens.vertMarque,
      ),
    );
  }
}
