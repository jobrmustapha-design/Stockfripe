import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../application/plateformes_provider.dart';
import '../domain/plateforme.dart';

/// Icône Material associée à une clé persistée.
IconData iconePlateforme(String cle) {
  return switch (cle) {
    'shopping_bag' => Icons.shopping_bag_outlined,
    'sell' => Icons.sell_outlined,
    'diamond' => Icons.diamond_outlined,
    'devices' => Icons.devices_outlined,
    'palette' => Icons.palette_outlined,
    'local_shipping' => Icons.local_shipping_outlined,
    'groups' => Icons.groups_outlined,
    'recycling' => Icons.recycling_outlined,
    'handshake' => Icons.handshake_outlined,
    'public' => Icons.public_outlined,
    'favorite' => Icons.favorite_outline,
    _ => Icons.storefront_outlined,
  };
}

/// Badge original d'une plateforme : pastille colorée, initiales et
/// petite icône. Aucun logo officiel n'est reproduit.
class BadgePlateforme extends StatelessWidget {
  const BadgePlateforme({
    super.key,
    required this.info,
    this.taille = 40,
    this.afficherIcone = true,
  });

  final PlateformeInfo info;
  final double taille;
  final bool afficherIcone;

  @override
  Widget build(BuildContext context) {
    final couleur = Color(info.couleur);
    return Semantics(
      label: 'Plateforme ${info.nom}',
      child: Container(
        width: taille,
        height: taille,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [couleur, Color.lerp(couleur, Colors.black, 0.25)!],
          ),
          borderRadius: BorderRadius.circular(taille * 0.3),
          boxShadow: [
            BoxShadow(
              color: couleur.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              info.initiales,
              style: TextStyle(
                fontFamily: 'Roboto',
                color: Colors.white,
                fontSize: taille * 0.36,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),
            if (afficherIcone)
              Positioned(
                right: taille * 0.06,
                bottom: taille * 0.06,
                child: Icon(
                  iconePlateforme(info.icone),
                  size: taille * 0.3,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Badge retrouvé par nom dans la liste de l'utilisateur.
class BadgePlateformeParNom extends ConsumerWidget {
  const BadgePlateformeParNom({super.key, required this.nom, this.taille = 40});

  final String nom;
  final double taille;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = trouverPlateforme(ref.watch(plateformesProvider), nom);
    return BadgePlateforme(info: info, taille: taille);
  }
}

/// Sélecteur de plateforme avec badges : plateformes actives (plus la
/// valeur courante si désactivée). Même clé/valeur que les anciens
/// DropdownMenu pour ne pas casser les tests ni les données.
class SelecteurPlateforme extends ConsumerWidget {
  const SelecteurPlateforme({
    super.key,
    required this.valeur,
    required this.onSelected,
    this.label = 'Plateforme',
  });

  final String? valeur;
  final ValueChanged<String?> onSelected;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposees = plateformesProposees(
      ref.watch(plateformesProvider),
      valeurCourante: valeur,
    );
    return DropdownMenu<String>(
      label: Text(label),
      initialSelection: valeur,
      expandedInsets: EdgeInsets.zero,
      dropdownMenuEntries: [
        for (final p in proposees)
          DropdownMenuEntry(
            value: p.nom,
            label: p.nom,
            leadingIcon: BadgePlateforme(
              info: p,
              taille: 30,
              afficherIcone: false,
            ),
          ),
      ],
      onSelected: onSelected,
    );
  }
}

/// Ligne « badge + nom » pour les listes (Bilan, DAC7, ventes).
class LignePlateforme extends ConsumerWidget {
  const LignePlateforme({super.key, required this.nom, this.taille = 32});

  final String nom;
  final double taille;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BadgePlateformeParNom(nom: nom, taille: taille),
        const SizedBox(width: AppTokens.espaceS),
        Flexible(child: Text(nom, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
