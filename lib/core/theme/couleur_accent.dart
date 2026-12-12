import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Nuances de bleu personnalisables (étape 16, V7).
///
/// L'identité reste bleue ; l'utilisateur choisit la nuance du
/// primaire (boutons, navigation, pastilles) en clair et en sombre.
/// Chaque nuance est vérifiée par test : contraste primaire/encre
/// et icône active/pastille ≥ 4,5 dans les deux thèmes.
enum NuanceBleue {
  royal(
    libelle: 'Bleu royal',
    primaireClair: AppTokens.vertMarque,
    primaireSombre: AppTokens.vertMarqueClair,
    pastilleClaire: AppTokens.pastilleOngletActifClair,
    pastilleSombre: AppTokens.pastilleOngletActifSombre,
  ),
  cyan(
    libelle: 'Cyan électrique',
    primaireClair: Color(0xFF0369A1),
    primaireSombre: Color(0xFF38BDF8),
    pastilleClaire: Color(0xFFE0F2FE),
    pastilleSombre: Color(0xFF082F49),
  ),
  nuit(
    libelle: 'Bleu nuit',
    primaireClair: Color(0xFF1E3A8A),
    primaireSombre: Color(0xFF93C5FD),
    pastilleClaire: Color(0xFFDBEAFE),
    pastilleSombre: Color(0xFF172554),
  ),
  indigo(
    libelle: 'Indigo',
    primaireClair: Color(0xFF4338CA),
    primaireSombre: Color(0xFFA5B4FC),
    pastilleClaire: Color(0xFFE0E7FF),
    pastilleSombre: Color(0xFF1E1B4B),
  );

  const NuanceBleue({
    required this.libelle,
    required this.primaireClair,
    required this.primaireSombre,
    required this.pastilleClaire,
    required this.pastilleSombre,
  });

  final String libelle;

  /// Primaire en mode clair (encre blanche dessus).
  final Color primaireClair;

  /// Primaire en mode sombre (encre bleu nuit dessus).
  final Color primaireSombre;

  /// Pastille onglet actif / chip sélectionné, mode clair.
  final Color pastilleClaire;

  /// Pastille onglet actif / chip sélectionné, mode sombre.
  final Color pastilleSombre;

  Color primaire(bool sombre) => sombre ? primaireSombre : primaireClair;

  Color pastille(bool sombre) => sombre ? pastilleSombre : pastilleClaire;

  /// Lecture tolérante d'une valeur persistée : inconnue ou absente
  /// = bleu royal (défaut historique).
  static NuanceBleue depuisNom(String? nom) {
    for (final nuance in NuanceBleue.values) {
      if (nuance.name == nom) return nuance;
    }
    return NuanceBleue.royal;
  }
}
