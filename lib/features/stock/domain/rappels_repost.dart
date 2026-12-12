import 'dart:convert';

/// Rappels de repost planifiés (étape 25, V15) : planifier le repost
/// d'une annonce (demain, dans 3 jours, dans 7 jours, date choisie),
/// rappel dans le centre de notifications quand l'échéance arrive,
/// « fait » = repost enregistré + rappel effacé. SharedPreferences,
/// sans migration Drift ; inclus dans la sauvegarde complète.
/// Logique pure testée (échéance, tri, dédup).

/// Clé SharedPreferences des rappels de repost.
const cleRappelsRepost = 'rappels_repost_v1';

/// Un rappel : reposter l'article [articleId] le jour [echeance]
/// (date seule, l'heure ne compte pas).
class RappelRepost {
  const RappelRepost({required this.articleId, required this.echeance});

  final int articleId;

  /// Jour d'échéance (heure ignorée dans les comparaisons).
  final DateTime echeance;

  /// Échu : le jour d'échéance est aujourd'hui ou passé.
  bool estEchu(DateTime maintenant) =>
      !_jour(echeance).isAfter(_jour(maintenant));

  Map<String, Object?> versJson() => {
    'articleId': articleId,
    'echeance': _jour(echeance).toIso8601String(),
  };

  static RappelRepost? depuisJson(Object? brut) {
    if (brut is! Map) return null;
    final id = brut['articleId'];
    final dateBrute = brut['echeance'];
    final date = dateBrute is String ? DateTime.tryParse(dateBrute) : null;
    if (id is! num || id.toInt() <= 0 || date == null) return null;
    return RappelRepost(articleId: id.toInt(), echeance: _jour(date));
  }
}

DateTime _jour(DateTime d) => DateTime(d.year, d.month, d.day);

/// Échéance proposée : dans [jours] jours à partir d'aujourd'hui
/// (demain = 1, etc.), date seule.
DateTime echeanceDansJours(DateTime maintenant, int jours) =>
    _jour(maintenant).add(Duration(days: jours < 0 ? 0 : jours));

/// Planifie (ou replanifie) le rappel d'un article : un seul rappel
/// par article, la nouvelle échéance remplace l'ancienne (dédup).
/// Liste retournée triée par échéance croissante.
List<RappelRepost> planifierRappel(
  List<RappelRepost> rappels, {
  required int articleId,
  required DateTime echeance,
}) {
  final liste = [
    for (final r in rappels)
      if (r.articleId != articleId) r,
    RappelRepost(articleId: articleId, echeance: _jour(echeance)),
  ]..sort(_comparer);
  return liste;
}

/// Efface le rappel d'un article (fait, ou annulé).
List<RappelRepost> effacerRappel(List<RappelRepost> rappels, int articleId) => [
  for (final r in rappels)
    if (r.articleId != articleId) r,
];

/// Rappel planifié pour un article, ou null.
RappelRepost? rappelDeArticle(List<RappelRepost> rappels, int articleId) {
  for (final r in rappels) {
    if (r.articleId == articleId) return r;
  }
  return null;
}

/// Rappels échus (à faire aujourd'hui ou en retard), plus anciens
/// d'abord.
List<RappelRepost> rappelsEchus(
  List<RappelRepost> rappels,
  DateTime maintenant,
) => [
  for (final r in rappels)
    if (r.estEchu(maintenant)) r,
]..sort(_comparer);

/// Rappels à venir (échéance future), plus proches d'abord.
List<RappelRepost> rappelsAVenir(
  List<RappelRepost> rappels,
  DateTime maintenant,
) => [
  for (final r in rappels)
    if (!r.estEchu(maintenant)) r,
]..sort(_comparer);

int _comparer(RappelRepost a, RappelRepost b) {
  final cmp = _jour(a.echeance).compareTo(_jour(b.echeance));
  return cmp != 0 ? cmp : a.articleId.compareTo(b.articleId);
}

/// Libellé d'échéance : « aujourd'hui », « demain », « en retard de
/// X j », « dans X j ».
String libelleEcheanceRappel(DateTime echeance, DateTime maintenant) {
  final ecart = _jour(echeance).difference(_jour(maintenant)).inDays;
  if (ecart == 0) return 'aujourd’hui';
  if (ecart == 1) return 'demain';
  if (ecart < 0) return 'en retard de ${-ecart} j';
  return 'dans $ecart j';
}

/// Sérialise les rappels (JSON liste).
String encoderRappelsRepost(List<RappelRepost> rappels) =>
    jsonEncode([for (final r in rappels) r.versJson()]);

/// Lecture tolérante : entrées illisibles ignorées, doublons par
/// article fusionnés (dernière échéance gagne), liste triée.
List<RappelRepost> decoderRappelsRepost(String? brut) {
  if (brut == null || brut.isEmpty) return const [];
  try {
    final decode = jsonDecode(brut);
    if (decode is! List) return const [];
    final parArticle = <int, RappelRepost>{};
    for (final e in decode) {
      final rappel = RappelRepost.depuisJson(e);
      if (rappel != null) parArticle[rappel.articleId] = rappel;
    }
    return parArticle.values.toList()..sort(_comparer);
  } catch (_) {
    return const [];
  }
}
