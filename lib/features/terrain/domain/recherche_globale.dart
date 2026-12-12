import 'dart:convert';

import '../../../core/data/database.dart';
import '../../aide/domain/contenu_aide.dart';
import '../../depenses/domain/depense.dart';
import '../../stock/domain/code_inventaire.dart';

/// Recherche globale (étape 21, V11 « Terrain ») : une requête cherche
/// partout — articles, ventes, dépenses, plateformes, aide FAQ —
/// insensible aux accents et à la casse. Résultats groupés par type,
/// requêtes récentes locales. Logique pure testée.

/// Clé SharedPreferences des requêtes récentes.
const cleRecherchesRecentes = 'recherches_recentes_v1';

/// Nombre maximum de requêtes récentes conservées.
const nombreRecherchesRecentesMax = 5;

/// Type d'un résultat de recherche globale.
enum TypeResultatRecherche {
  article('Articles'),
  vente('Ventes'),
  depense('Dépenses'),
  plateforme('Plateformes'),
  aide('Aide');

  const TypeResultatRecherche(this.libelle);
  final String libelle;
}

/// Un résultat : titre, sous-titre et route de navigation au tap.
class ResultatRecherche {
  const ResultatRecherche({
    required this.type,
    required this.titre,
    required this.sousTitre,
    required this.route,
  });

  final TypeResultatRecherche type;
  final String titre;
  final String sousTitre;

  /// Route go_router ouverte au tap.
  final String route;
}

/// Vrai si tous les mots de la requête apparaissent dans [texte]
/// (insensible aux accents/casse). Requête vide = faux.
bool correspondRecherche(String texte, String requete) {
  final mots = normaliserRecherche(requete)
      .split(' ')
      .where((m) => m.isNotEmpty)
      .toList();
  if (mots.isEmpty) return false;
  final cible = normaliserRecherche(texte);
  return mots.every(cible.contains);
}

String _euros(double valeur) =>
    '${valeur.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Cherche partout et retourne les résultats groupés par type
/// (ordre : articles, ventes, dépenses, plateformes, aide).
/// Requête vide = aucun résultat.
List<ResultatRecherche> chercherPartout({
  required String requete,
  required List<Article> articles,
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required List<String> plateformes,
  List<QuestionFaq> faq = faqStockFripe,
}) {
  if (normaliserRecherche(requete).isEmpty) return const [];
  return [
    for (final a in articles)
      if (rechercheCorrespondAuCode(requete, a.id) ||
          correspondRecherche(
            '${a.nom} ${a.categorie} ${a.lieuAchat} ${a.plateforme} '
            '${codeInventaire(a.id)}',
            requete,
          ))
        ResultatRecherche(
          type: TypeResultatRecherche.article,
          titre: a.nom,
          sousTitre:
              '${codeInventaire(a.id)} · ${a.categorie} · '
              '${StatutArticle.depuisCode(a.statut).libelle} · '
              'acheté ${_euros(a.prixAchat)}',
          route: '/stock/${a.id}/modifier',
        ),
    for (final v in ventes)
      if (rechercheCorrespondAuCode(requete, v.article.id) ||
          correspondRecherche(
            '${v.article.nom} ${v.article.categorie} ${v.vente.plateforme} '
            'vente vendu ${codeInventaire(v.article.id)}',
            requete,
          ))
        ResultatRecherche(
          type: TypeResultatRecherche.vente,
          titre: v.article.nom,
          sousTitre:
              'Vendu ${_euros(v.vente.prixReel)}'
              '${v.vente.plateforme.isEmpty ? '' : ' sur ${v.vente.plateforme}'}',
          route: '/ventes/recu/${v.vente.id}',
        ),
    for (final d in depenses)
      if (correspondRecherche(
        '${d.libelle} ${CategorieDepense.depuisCode(d.categorie).libelle} '
        '${d.note} depense',
        requete,
      ))
        ResultatRecherche(
          type: TypeResultatRecherche.depense,
          titre: d.libelle,
          sousTitre:
              '${CategorieDepense.depuisCode(d.categorie).libelle} · '
              '${_euros(d.montant)}',
          route: '/depenses',
        ),
    for (final p in plateformes)
      if (correspondRecherche(p, requete))
        ResultatRecherche(
          type: TypeResultatRecherche.plateforme,
          titre: p,
          sousTitre: 'Mes plateformes',
          route: '/plateformes',
        ),
    for (final q in filtrerFaq(faq, requete))
      ResultatRecherche(
        type: TypeResultatRecherche.aide,
        titre: q.question,
        sousTitre: 'Aide',
        route: '/aide',
      ),
  ];
}

/// Groupe les résultats par type, dans l'ordre des types, en omettant
/// les groupes vides.
List<({TypeResultatRecherche type, List<ResultatRecherche> resultats})>
grouperResultats(List<ResultatRecherche> resultats) => [
  for (final type in TypeResultatRecherche.values)
    if (resultats.any((r) => r.type == type))
      (
        type: type,
        resultats: [
          for (final r in resultats)
            if (r.type == type) r,
        ],
      ),
];

/// Ajoute une requête aux récentes : plus récente d'abord, doublons
/// (insensibles accents/casse) fusionnés, plafond respecté.
/// Requête vide ou trop courte (< 2 caractères) ignorée.
List<String> ajouterRequeteRecente(List<String> recentes, String requete) {
  final propre = requete.trim();
  if (propre.length < 2) return List.of(recentes);
  final cle = normaliserRecherche(propre);
  return [
    propre,
    for (final r in recentes)
      if (normaliserRecherche(r) != cle) r,
  ].take(nombreRecherchesRecentesMax).toList();
}

/// Sérialise les requêtes récentes (JSON).
String encoderRecherchesRecentes(List<String> recentes) =>
    jsonEncode(recentes.take(nombreRecherchesRecentesMax).toList());

/// Lecture tolérante des requêtes récentes.
List<String> decoderRecherchesRecentes(String? brut) {
  if (brut == null || brut.isEmpty) return const [];
  try {
    final decode = jsonDecode(brut);
    if (decode is! List) return const [];
    return [
      for (final e in decode)
        if (e is String && e.trim().isNotEmpty) e.trim(),
    ].take(nombreRecherchesRecentesMax).toList();
  } catch (_) {
    return const [];
  }
}
