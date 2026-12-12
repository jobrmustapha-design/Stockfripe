import 'dart:convert';

import '../../../core/data/database.dart';
import '../../dashboard/domain/bilan_pro.dart';

/// Actions sur les articles dormants (étape 14, V5) : baisse de prix
/// en 1 tap et « marquer reposté » qui repousse l'alerte de dormance.
/// Logique pure testée. Les dates de repost vivent en
/// SharedPreferences (aucune migration Drift) : map id -> date ISO.

/// Clé SharedPreferences des dates de repost.
const cleReposts = 'reposts_v1';

/// Date de référence de la dormance : le dernier repost s'il est
/// postérieur à l'achat, sinon la date d'achat.
DateTime dateReferenceDormance(Article article, DateTime? dateRepost) {
  if (dateRepost != null && dateRepost.isAfter(article.dateAchat)) {
    return dateRepost;
  }
  return article.dateAchat;
}

/// Âge de dormance en jours (depuis achat ou dernier repost).
int ageDormance(Article article, DateTime maintenant, DateTime? dateRepost) =>
    maintenant.difference(dateReferenceDormance(article, dateRepost)).inDays;

/// Article dormant : non vendu et âge de dormance ≥ 30 jours.
bool estDormant(Article article, DateTime maintenant, DateTime? dateRepost) {
  if (article.statut == StatutArticle.vendu.code) return false;
  return palierDormance(ageDormance(article, maintenant, dateRepost)) != null;
}

/// Palier de dormance actuel (30/60/90) ou null.
int? palierDormanceArticle(
  Article article,
  DateTime maintenant,
  DateTime? dateRepost,
) {
  if (article.statut == StatutArticle.vendu.code) return null;
  return palierDormance(ageDormance(article, maintenant, dateRepost));
}

/// Repost récent (< 30 jours) : badge « Reposté le … » à afficher.
bool repostRecent(DateTime? dateRepost, DateTime maintenant) {
  if (dateRepost == null) return false;
  final age = maintenant.difference(dateRepost).inDays;
  return age >= 0 && age < 30;
}

/// Prix après la baisse suggérée pour un article dormant (bornée par
/// le prix plancher si fourni). Null si pas de prix visé exploitable.
double? prixApresBaisseDormant(
  Article article,
  DateTime maintenant,
  DateTime? dateRepost, {
  double? prixPlancherArticle,
}) {
  final palier = palierDormanceArticle(article, maintenant, dateRepost);
  if (palier == null) return null;
  return prixSuggereDormant(
    prixVenteVise: article.prixVenteVise,
    palierJours: palier,
    prixPlancherArticle: prixPlancherArticle,
  );
}

/// Sérialise les dates de repost (JSON id -> ISO 8601).
String encoderReposts(Map<int, DateTime> reposts) => jsonEncode({
  for (final e in reposts.entries) '${e.key}': e.value.toIso8601String(),
});

/// Lecture tolérante : toute entrée illisible est ignorée.
Map<int, DateTime> decoderReposts(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final reposts = <int, DateTime>{};
    for (final e in decode.entries) {
      final id = int.tryParse('${e.key}');
      final date = e.value is String
          ? DateTime.tryParse(e.value as String)
          : null;
      if (id != null && date != null) reposts[id] = date;
    }
    return reposts;
  } catch (_) {
    return const {};
  }
}
