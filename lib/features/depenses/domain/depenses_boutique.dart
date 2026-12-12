import 'dart:convert';

import '../../../core/data/database.dart';
import '../../compte/domain/articles_boutique.dart' show filtreSansBoutique;
import '../../compte/domain/boutiques.dart';

/// Dépenses par boutique (étape 26, V16) : chaque dépense annexe
/// peut être rattachée à un profil boutique, via un mapping
/// SharedPreferences depenseId -> boutiqueId, sans migration Drift
/// (même choix que les articles V15). Filtre sur l'écran Dépenses,
/// total par boutique dans les stats Mon compte. Non rattachée (ou
/// boutique supprimée) = « Sans boutique ». Le mapping voyage dans
/// la sauvegarde complète (liste blanche). Logique pure testée.

/// Clé SharedPreferences du mapping dépense -> boutique.
const cleDepensesBoutique = 'depenses_boutique_v1';

/// Mapping depenseId -> boutiqueId.
typedef DepensesBoutique = Map<int, String>;

/// Rattache une dépense à une boutique ; null/vide = détacher.
DepensesBoutique rattacherDepense(
  DepensesBoutique mapping, {
  required int depenseId,
  required String? boutiqueId,
}) {
  final propre = boutiqueId?.trim() ?? '';
  if (propre.isEmpty) {
    if (!mapping.containsKey(depenseId)) return mapping;
    return {...mapping}..remove(depenseId);
  }
  if (mapping[depenseId] == propre) return mapping;
  return {...mapping, depenseId: propre};
}

/// Boutique d'une dépense, ou null si non rattachée ou supprimée.
String? boutiqueDeDepense(
  DepensesBoutique mapping,
  int depenseId,
  EtatBoutiques boutiques,
) {
  final id = mapping[depenseId];
  if (id == null) return null;
  return boutiques.boutiques.any((b) => b.id == id) ? id : null;
}

/// Filtre des dépenses par boutique : [filtre] null = toutes,
/// [filtreSansBoutique] = non rattachées, sinon l'id d'une boutique.
List<Depense> filtrerDepensesParBoutique(
  List<Depense> depenses,
  DepensesBoutique mapping,
  EtatBoutiques boutiques,
  String? filtre,
) {
  if (filtre == null) return depenses;
  return [
    for (final d in depenses)
      if (filtre == filtreSansBoutique
          ? boutiqueDeDepense(mapping, d.id, boutiques) == null
          : boutiqueDeDepense(mapping, d.id, boutiques) == filtre)
        d,
  ];
}

/// Total des dépenses rattachées à une boutique (null = sans
/// boutique), toutes dates confondues : sert aux stats Mon compte.
double totalDepensesBoutique({
  required List<Depense> depenses,
  required DepensesBoutique mapping,
  required EtatBoutiques boutiques,
  required String? boutiqueId,
}) => depenses
    .where((d) => boutiqueDeDepense(mapping, d.id, boutiques) == boutiqueId)
    .fold<double>(0, (t, d) => t + d.montant);

/// Sérialise le mapping (JSON id dépense -> id boutique).
String encoderDepensesBoutique(DepensesBoutique mapping) =>
    jsonEncode({for (final e in mapping.entries) '${e.key}': e.value});

/// Lecture tolérante : entrées illisibles ignorées.
DepensesBoutique decoderDepensesBoutique(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final mapping = <int, String>{};
    for (final e in decode.entries) {
      final id = int.tryParse('${e.key}');
      final boutique = e.value;
      if (id != null && id > 0 && boutique is String && boutique.isNotEmpty) {
        mapping[id] = boutique;
      }
    }
    return mapping;
  } catch (_) {
    return const {};
  }
}
