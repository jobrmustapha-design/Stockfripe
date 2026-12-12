/// Codes inventaire (étape 15, V6) : code lisible dérivé de l'id
/// (`SF-0001`), recherche par code dans le stock et texte d'étiquettes
/// prêt à imprimer. Logique pure testée, aucune donnée supplémentaire
/// à stocker : le code se recalcule depuis l'id existant.
library;

import '../../../core/data/database.dart';

/// Code inventaire d'un article : `SF-` + id sur 4 chiffres minimum
/// (les ids au-delà de 9999 gardent leur longueur naturelle).
String codeInventaire(int id) => 'SF-${id.toString().padLeft(4, '0')}';

/// Id retrouvé depuis un code saisi (`SF-0001`, `sf 1`, `0001`, `1`…),
/// ou null si la saisie ne ressemble pas à un code. Tolère espaces,
/// tirets et casse pour la recherche rapide.
int? idDepuisCode(String saisie) {
  final propre = saisie.trim().toLowerCase().replaceAll(RegExp(r'[\s\-_]'), '');
  final sansPrefixe = propre.startsWith('sf') ? propre.substring(2) : propre;
  if (sansPrefixe.isEmpty || !RegExp(r'^\d+$').hasMatch(sansPrefixe)) {
    return null;
  }
  final id = int.tryParse(sansPrefixe);
  return (id == null || id <= 0) ? null : id;
}

/// Vrai si [recherche] désigne le code de l'article [id] : code complet
/// ou partiel (`SF-00`, `sf-1`…) pour retrouver un article en tapant
/// le début de son étiquette.
bool rechercheCorrespondAuCode(String recherche, int id) {
  final propre = recherche.trim().toLowerCase().replaceAll(' ', '');
  if (propre.isEmpty) return false;
  final code = codeInventaire(id).toLowerCase();
  if (code.startsWith(propre)) return true;
  final idSaisi = idDepuisCode(recherche);
  return idSaisi != null && idSaisi == id;
}

/// Prix affiché sur une étiquette : prix visé si renseigné, sinon prix
/// d'achat (mentionné comme tel dans le texte).
double prixEtiquette(Article article) =>
    article.prixVenteVise ?? article.prixAchat;

/// Texte d'étiquettes prêt à copier/partager/imprimer : une ligne par
/// article actif (non vendu), triées par code croissant.
/// Format : `SF-0001 · Nom · 20,00 € · Catégorie`.
String texteEtiquettes(List<Article> articles) {
  final actifs = [
    for (final a in articles)
      if (a.statut != StatutArticle.vendu.code) a,
  ]..sort((a, b) => a.id.compareTo(b.id));
  if (actifs.isEmpty) {
    return 'Étiquettes StockFripe\nAucun article actif.';
  }
  final lignes = <String>[
    'Étiquettes StockFripe (${actifs.length} article'
        '${actifs.length > 1 ? 's' : ''})',
    for (final a in actifs)
      '${codeInventaire(a.id)} · ${a.nom} · '
          '${prixEtiquette(a).toStringAsFixed(2).replaceAll('.', ',')} €'
          '${a.prixVenteVise == null ? ' (prix d’achat)' : ''}'
          ' · ${a.categorie}',
  ];
  return lignes.join('\n');
}

/// Contenu du QR code d'étiquette (étape 22, V12) : texte simple
/// lisible par n'importe quel scanner — code, nom et prix visé.
/// Aucun lien externe, aucune donnée personnelle.
String texteQrEtiquette(Article article) {
  final prix = prixEtiquette(article).toStringAsFixed(2).replaceAll('.', ',');
  final mention = article.prixVenteVise == null
      ? 'Prix d’achat : $prix €'
      : 'Prix visé : $prix €';
  return '${codeInventaire(article.id)}\n${article.nom}\n$mention';
}
