import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Nuances de bleu personnalisables (étape 16, V7 ; 8 nuances
/// depuis l'étape 27, V17 — toujours famille bleue, variantes
/// bleu-vert, azur, pervenche et violet bleuté).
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
  ),
  turquoise(
    libelle: 'Turquoise',
    primaireClair: Color(0xFF0F766E),
    primaireSombre: Color(0xFF5EEAD4),
    pastilleClaire: Color(0xFFCCFBF1),
    pastilleSombre: Color(0xFF042F2E),
  ),
  azur(
    libelle: 'Bleu azur',
    primaireClair: Color(0xFF0369A1),
    primaireSombre: Color(0xFF7DD3FC),
    pastilleClaire: Color(0xFFE0F2FE),
    pastilleSombre: Color(0xFF082F49),
  ),
  pervenche(
    libelle: 'Pervenche',
    primaireClair: Color(0xFF3B5BDB),
    primaireSombre: Color(0xFFA5C4FF),
    pastilleClaire: Color(0xFFE3EBFF),
    pastilleSombre: Color(0xFF16265C),
  ),
  violet(
    libelle: 'Violet bleuté',
    primaireClair: Color(0xFF6D28D9),
    primaireSombre: Color(0xFFC4B5FD),
    pastilleClaire: Color(0xFFEDE9FE),
    pastilleSombre: Color(0xFF2E1065),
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
