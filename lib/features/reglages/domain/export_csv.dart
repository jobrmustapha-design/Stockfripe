import '../../../core/data/database.dart';
import '../../contacts/domain/contacts.dart';
import '../../depenses/domain/depense.dart';
import '../../stock/domain/code_inventaire.dart';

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

/// En-tête de la section dépenses du livre des recettes (étape 19).
const enteteCsvDepenses = 'Date;Dépense;Catégorie;Montant;Note';

/// Génère le livre des recettes des ventes, trié par date croissante
/// (fonction pure, testée). Si des dépenses annexes sont fournies,
/// une section « Dépenses » triée par date est ajoutée à la suite.
/// Estimation indicative, pas un document comptable officiel.
String genererCsvLivreRecettes(
  List<VenteAvecArticle> ventes, {
  List<Depense> depenses = const [],
}) {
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
  if (depenses.isNotEmpty) {
    final triees = [...depenses]..sort((a, b) => a.date.compareTo(b.date));
    lignes
      ..write('\n\nDépenses annexes')
      ..write('\n$enteteCsvDepenses');
    for (final d in triees) {
      lignes
        ..write('\n')
        ..write(_date(d.date))
        ..write(';')
        ..write(_csv(d.libelle))
        ..write(';')
        ..write(_csv(CategorieDepense.depuisCode(d.categorie).libelle))
        ..write(';')
        ..write(_montant(d.montant))
        ..write(';')
        ..write(_csv(d.note));
    }
  }
  return lignes.toString();
}

/// En-tête de l'export complet du stock (étape 24, V14). Les sept
/// premières colonnes reprennent exactement l'ordre de l'import
/// d'articles par collage (nom;catégorie;prix d'achat;date d'achat;
/// prix de vente visé;plateforme;lieu d'achat) : le fichier est donc
/// réimportable tel quel par l'import stock existant. Les colonnes
/// suivantes (code, statut, frais, vente) sont informatives et
/// ignorées à la réimportation — un article vendu réimporté repart
/// donc en stock actif, et les photos ne transitent pas par CSV.
const enteteCsvStock =
    'Nom;Catégorie;Prix d\'achat;Date d\'achat;Prix de vente visé;'
    'Plateforme;Lieu d\'achat;Code;Statut;Frais d\'envoi estimé;'
    'Autres frais;Date de vente;Prix de vente;Frais réels';

String _dateIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Génère l'export CSV complet des articles (actifs et vendus),
/// séparateur « ; », décimales françaises, dates ISO. [ventes]
/// fournit la vente de chaque article vendu (colonnes de fin).
/// Fonction pure, testée.
String genererCsvStock(List<Article> articles, List<Vente> ventes) {
  final venteParArticle = {for (final v in ventes) v.articleId: v};
  final tries = [...articles]..sort((a, b) => a.id.compareTo(b.id));
  final lignes = StringBuffer(enteteCsvStock);
  for (final a in tries) {
    final vente = venteParArticle[a.id];
    lignes
      ..write('\n')
      ..write(_csv(a.nom))
      ..write(';')
      ..write(_csv(a.categorie))
      ..write(';')
      ..write(_montant(a.prixAchat))
      ..write(';')
      ..write(_dateIso(a.dateAchat))
      ..write(';')
      ..write(a.prixVenteVise == null ? '' : _montant(a.prixVenteVise!))
      ..write(';')
      ..write(_csv(a.plateforme))
      ..write(';')
      ..write(_csv(a.lieuAchat))
      ..write(';')
      ..write(codeInventaire(a.id))
      ..write(';')
      ..write(_csv(StatutArticle.depuisCode(a.statut).libelle))
      ..write(';')
      ..write(_montant(a.fraisEnvoiEstime))
      ..write(';')
      ..write(_montant(a.autresFrais))
      ..write(';')
      ..write(vente == null ? '' : _dateIso(vente.dateVente))
      ..write(';')
      ..write(vente == null ? '' : _montant(vente.prixReel))
      ..write(';')
      ..write(vente == null ? '' : _montant(vente.fraisReels));
  }
  return lignes.toString();
}

/// En-tête de l'export CSV du carnet de contacts (étape 28, V18).
const enteteCsvContacts = 'Nom;Type;Coordonnées;Note';

/// Génère l'export CSV des contacts (acheteurs et fournisseurs),
/// séparateur « ; », valeurs texte protégées. Fonction pure, testée.
/// Les coordonnées sont celles saisies par l'utilisateur : le fichier
/// ne quitte l'appareil que par son partage explicite.
String genererCsvContacts(List<Contact> contacts) {
  final lignes = StringBuffer(enteteCsvContacts);
  for (final c in contacts) {
    lignes
      ..write('\n')
      ..write(_csv(c.nom))
      ..write(';')
      ..write(_csv(c.type.libelle))
      ..write(';')
      ..write(_csv(c.coordonnees))
      ..write(';')
      ..write(_csv(c.note));
  }
  return lignes.toString();
}
