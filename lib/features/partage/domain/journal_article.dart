import 'dart:convert';

import '../../terrain/domain/historique_prix.dart';

/// Journal d'un article (étape 23, V13) : historique des
/// modifications (création, plateforme, statut, repost, photo),
/// stocké en SharedPreferences JSON borné par article, sans
/// migration Drift. Les changements de prix visé restent dans
/// l'historique des prix existant (V11) et sont fusionnés à
/// l'affichage, sans doublon. Logique pure testée.

/// Clé SharedPreferences du journal des articles.
const cleJournalArticle = 'journal_article_v1';

/// Nombre maximum d'événements conservés par article.
const nombreEvenementsJournalMax = 50;

/// Type d'événement du journal d'un article.
enum TypeEvenementArticle {
  creation('Création'),
  prixVise('Prix visé'),
  plateforme('Plateforme'),
  statut('Statut'),
  vente('Vente'),
  repost('Repost'),
  photo('Photo'),
  modification('Modification');

  const TypeEvenementArticle(this.libelle);
  final String libelle;

  static TypeEvenementArticle depuisCode(String? code) =>
      TypeEvenementArticle.values.firstWhere(
        (t) => t.name == code,
        orElse: () => TypeEvenementArticle.modification,
      );
}

/// Un événement du journal : date, type, détail lisible.
class EvenementArticle {
  const EvenementArticle({
    required this.date,
    required this.type,
    required this.detail,
  });

  final DateTime date;
  final TypeEvenementArticle type;
  final String detail;

  Map<String, Object?> versJson() => {
    'date': date.toIso8601String(),
    'type': type.name,
    'detail': detail,
  };

  /// Lecture tolérante d'une entrée JSON (null si illisible).
  static EvenementArticle? depuisJson(Object? brut) {
    if (brut is! Map) return null;
    final dateBrute = brut['date'];
    final date = dateBrute is String ? DateTime.tryParse(dateBrute) : null;
    if (date == null) return null;
    final detail = brut['detail'];
    return EvenementArticle(
      date: date,
      type: TypeEvenementArticle.depuisCode(brut['type'] as String?),
      detail: detail is String ? detail : '',
    );
  }
}

/// Journal complet : id d'article -> événements (plus récent
/// d'abord dans chaque liste).
typedef JournalArticles = Map<int, List<EvenementArticle>>;

/// Ajoute un événement, sauf doublon strict (même type, même détail,
/// même seconde) pour éviter les doubles enregistrements des flux.
/// Retourne le nouveau journal, liste triée et plafonnée.
JournalArticles ajouterEvenementJournal(
  JournalArticles journal, {
  required int articleId,
  required TypeEvenementArticle type,
  required String detail,
  DateTime? date,
}) {
  final quand = date ?? DateTime.now();
  final existants = journal[articleId] ?? const <EvenementArticle>[];
  final doublon = existants.any(
    (e) =>
        e.type == type &&
        e.detail == detail &&
        e.date.difference(quand).inSeconds.abs() < 2,
  );
  if (doublon) return journal;
  final entrees = [
    EvenementArticle(date: quand, type: type, detail: detail),
    ...existants,
  ]..sort((a, b) => b.date.compareTo(a.date));
  return {
    ...journal,
    articleId: entrees.take(nombreEvenementsJournalMax).toList(),
  };
}

/// Fusionne le journal et l'historique des prix visés (V11) en une
/// seule chronologie plus récente d'abord. Les prix ne sont pas
/// ré-enregistrés dans le journal : aucune duplication.
List<EvenementArticle> fusionnerJournalEtPrix({
  required List<EvenementArticle> evenements,
  required List<ChangementPrix> changementsPrix,
  required String Function(double?) formaterPrix,
}) {
  final fusion = <EvenementArticle>[
    ...evenements,
    for (final c in changementsPrix)
      EvenementArticle(
        date: c.date,
        type: TypeEvenementArticle.prixVise,
        detail:
            '${formaterPrix(c.ancienPrix)} → '
            '${formaterPrix(c.nouveauPrix)} (${c.source.libelle})',
      ),
  ]..sort((a, b) => b.date.compareTo(a.date));
  return fusion.take(nombreEvenementsJournalMax).toList();
}

/// Sérialise le journal (JSON id -> liste d'événements).
String encoderJournalArticles(JournalArticles journal) => jsonEncode({
  for (final e in journal.entries)
    '${e.key}': [for (final ev in e.value) ev.versJson()],
});

/// Lecture tolérante : entrées illisibles ignorées, listes triées
/// plus récent d'abord et plafonnées.
JournalArticles decoderJournalArticles(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final journal = <int, List<EvenementArticle>>{};
    for (final e in decode.entries) {
      final id = int.tryParse('${e.key}');
      if (id == null || id <= 0 || e.value is! List) continue;
      final entrees = <EvenementArticle>[
        for (final brutEntree in e.value as List)
          ?EvenementArticle.depuisJson(brutEntree),
      ]..sort((a, b) => b.date.compareTo(a.date));
      if (entrees.isNotEmpty) {
        journal[id] = entrees.take(nombreEvenementsJournalMax).toList();
      }
    }
    return journal;
  } catch (_) {
    return const {};
  }
}
