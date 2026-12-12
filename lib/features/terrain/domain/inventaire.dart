import 'dart:convert';

import '../../../core/data/database.dart';
import '../../aide/domain/contenu_aide.dart' show normaliserRecherche;
import '../../stock/domain/code_inventaire.dart';

/// Mode inventaire (étape 21, V11 « Terrain ») : session de comptage
/// des articles actifs, cochés au fur et à mesure sur le terrain.
/// La session vit en SharedPreferences (reprendre plus tard), le
/// stock lui-même n'est jamais modifié. Logique pure testée.

/// Clé SharedPreferences de la session d'inventaire.
const cleSessionInventaire = 'inventaire_v1';

/// Filtre d'affichage de la session de comptage.
enum FiltreInventaire {
  tous('Tous'),
  restants('Restants'),
  trouves('Trouvés');

  const FiltreInventaire(this.libelle);
  final String libelle;
}

/// Session de comptage en cours : articles trouvés, début, état.
class SessionInventaire {
  const SessionInventaire({
    this.trouves = const {},
    this.debut,
    this.terminee = false,
  });

  /// Ids des articles cochés « présents ».
  final Set<int> trouves;

  /// Début de la session (null = pas encore commencée).
  final DateTime? debut;

  /// Session terminée (résumé des écarts déjà affiché) : on peut la
  /// reprendre ou la réinitialiser.
  final bool terminee;

  bool get commencee => debut != null;

  SessionInventaire copier({
    Set<int>? trouves,
    DateTime? debut,
    bool? terminee,
  }) => SessionInventaire(
    trouves: trouves ?? this.trouves,
    debut: debut ?? this.debut,
    terminee: terminee ?? this.terminee,
  );

  /// Coche/décoche un article ; démarre la session au premier geste.
  SessionInventaire basculer(int articleId, {DateTime? maintenant}) {
    final nouveaux = {...trouves};
    if (!nouveaux.remove(articleId)) nouveaux.add(articleId);
    return SessionInventaire(
      trouves: nouveaux,
      debut: debut ?? maintenant ?? DateTime.now(),
      terminee: false,
    );
  }
}

/// Articles concernés par l'inventaire : actifs (non vendus),
/// triés par code croissant pour suivre les étiquettes.
List<Article> articlesInventaire(List<Article> articles) => [
  for (final a in articles)
    if (a.statut != StatutArticle.vendu.code) a,
]..sort((a, b) => a.id.compareTo(b.id));

/// Progression du comptage sur les articles actifs actuels.
/// Les ids cochés qui ne sont plus actifs sont ignorés.
({int trouves, int total, double fraction}) progressionInventaire(
  SessionInventaire session,
  List<Article> articles,
) {
  final actifs = articlesInventaire(articles);
  final trouves = actifs.where((a) => session.trouves.contains(a.id)).length;
  return (
    trouves: trouves,
    total: actifs.length,
    fraction: actifs.isEmpty ? 1 : trouves / actifs.length,
  );
}

/// Articles actifs non cochés : les écarts (manquants) de la session.
List<Article> manquantsInventaire(
  SessionInventaire session,
  List<Article> articles,
) => [
  for (final a in articlesInventaire(articles))
    if (!session.trouves.contains(a.id)) a,
];

/// Capital d'achat concerné par les articles manquants.
double capitalManquantInventaire(
  SessionInventaire session,
  List<Article> articles,
) => manquantsInventaire(
  session,
  articles,
).fold<double>(0, (t, a) => t + a.prixAchat);

/// Liste affichée selon filtre + recherche (nom, catégorie, lieu,
/// code SF — insensible aux accents et à la casse).
List<Article> filtrerInventaire({
  required SessionInventaire session,
  required List<Article> articles,
  required FiltreInventaire filtre,
  String recherche = '',
}) {
  final mots = normaliserRecherche(recherche)
      .split(' ')
      .where((m) => m.isNotEmpty)
      .toList();
  return [
    for (final a in articlesInventaire(articles))
      if (switch (filtre) {
            FiltreInventaire.tous => true,
            FiltreInventaire.restants => !session.trouves.contains(a.id),
            FiltreInventaire.trouves => session.trouves.contains(a.id),
          } &&
          (mots.isEmpty ||
              rechercheCorrespondAuCode(recherche, a.id) ||
              mots.every(
                (m) =>
                    normaliserRecherche(a.nom).contains(m) ||
                    normaliserRecherche(a.categorie).contains(m) ||
                    normaliserRecherche(a.lieuAchat).contains(m) ||
                    normaliserRecherche(codeInventaire(a.id)).contains(m),
              )))
        a,
  ];
}

/// Sérialise la session (JSON : ids triés, début ISO, terminée).
String encoderSessionInventaire(SessionInventaire session) => jsonEncode({
  'trouves': session.trouves.toList()..sort(),
  'debut': session.debut?.toIso8601String(),
  'terminee': session.terminee,
});

/// Lecture tolérante : toute donnée illisible donne une session vide,
/// les entrées invalides sont ignorées une à une.
SessionInventaire decoderSessionInventaire(String? brut) {
  if (brut == null || brut.isEmpty) return const SessionInventaire();
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const SessionInventaire();
    final trouves = <int>{};
    final liste = decode['trouves'];
    if (liste is List) {
      for (final e in liste) {
        final id = e is int ? e : int.tryParse('$e');
        if (id != null && id > 0) trouves.add(id);
      }
    }
    final debutBrut = decode['debut'];
    return SessionInventaire(
      trouves: trouves,
      debut: debutBrut is String ? DateTime.tryParse(debutBrut) : null,
      terminee: decode['terminee'] == true,
    );
  } catch (_) {
    return const SessionInventaire();
  }
}
