import '../../../core/data/database.dart';

/// En-tête du CSV d'export des ventes (séparateur « ; » pour Excel FR).
const enteteCsvVentes =
    'Article;Catégorie;Date d\'achat;Prix d\'achat;Date de vente;'
    'Prix de vente;Frais réels;Plateforme;Marge réelle';

/// Échappe une valeur texte pour un CSV (guillemets doublés, encadrés si
/// nécessaire).
String _csv(String valeur) {
  final protegee = valeur.replaceAll('"', '""');
  return '"$protegee"';
}

/// Formate un montant à la française (virgule) pour l'export.
String _montant(double valeur) =>
    valeur.toStringAsFixed(2).replaceAll('.', ',');

/// Formate une date en JJ/MM/AAAA.
String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Génère le contenu CSV des ventes (fonction pure, testée).
String genererCsvVentes(List<VenteAvecArticle> ventes) {
  final lignes = StringBuffer(enteteCsvVentes);
  for (final v in ventes) {
    lignes
      ..write('\n')
      ..write(_csv(v.article.nom))
      ..write(';')
      ..write(_csv(v.article.categorie))
      ..write(';')
      ..write(_date(v.article.dateAchat))
      ..write(';')
      ..write(_montant(v.article.prixAchat))
      ..write(';')
      ..write(_date(v.vente.dateVente))
      ..write(';')
      ..write(_montant(v.vente.prixReel))
      ..write(';')
      ..write(_montant(v.vente.fraisReels))
      ..write(';')
      ..write(_csv(v.vente.plateforme))
      ..write(';')
      ..write(_montant(v.margeReelle));
  }
  return lignes.toString();
}

/// En-tête du livre des recettes simplifié (étape 10, V1-5).
const enteteCsvLivreRecettes =
    'Date de vente;Article;Catégorie;Plateforme;Recette (prix de vente);'
    'Frais réels;Prix d\'achat;Marge réelle';

/// Génère le livre des recettes des ventes, trié par date croissante
/// (fonction pure, testée). Estimation indicative, pas un document
/// comptable officiel.
String genererCsvLivreRecettes(List<VenteAvecArticle> ventes) {
  final triees = [...ventes]
    ..sort((a, b) => a.vente.dateVente.compareTo(b.vente.dateVente));
  final lignes = StringBuffer(enteteCsvLivreRecettes);
  for (final v in triees) {
    lignes
      ..write('\n')
      ..write(_date(v.vente.dateVente))
      ..write(';')
      ..write(_csv(v.article.nom))
      ..write(';')
      ..write(_csv(v.article.categorie))
      ..write(';')
      ..write(_csv(v.vente.plateforme))
      ..write(';')
      ..write(_montant(v.vente.prixReel))
      ..write(';')
      ..write(_montant(v.vente.fraisReels))
      ..write(';')
      ..write(_montant(v.article.prixAchat))
      ..write(';')
      ..write(_montant(v.margeReelle));
  }
  return lignes.toString();
}
