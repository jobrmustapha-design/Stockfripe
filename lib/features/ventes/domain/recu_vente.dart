import '../../../core/data/database.dart';
import '../../stock/domain/code_inventaire.dart';

/// Reçu de vente (étape 17, V8) : document honnête pour une vente
/// entre particuliers. Ce n'est pas une facture : pas de TVA, pas de
/// numéro SIRET inventé, juste la trace claire de la transaction.
/// Logique pure testée, aucun accès base.

/// Mention légale affichée sur chaque reçu.
const mentionRecu = 'Vente entre particuliers — TVA non applicable';

/// Numéro de reçu dérivé de la date de vente et de l'id de la vente :
/// `REC-AAAAMMJJ-id` (ex. `REC-20261212-3`). Stable et unique, sans
/// compteur à stocker.
String numeroRecu(DateTime dateVente, int venteId) {
  final a = dateVente.year.toString().padLeft(4, '0');
  final m = dateVente.month.toString().padLeft(2, '0');
  final j = dateVente.day.toString().padLeft(2, '0');
  return 'REC-$a$m$j-$venteId';
}

/// Montant au format français : `45,00 €` (signe conservé).
String formaterEurosRecu(double valeur) =>
    '${valeur.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Date au format français : `12/12/2026`.
String formaterDateRecu(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/'
    '${date.year.toString().padLeft(4, '0')}';

/// Données d'un reçu, prêtes à afficher ou à formater en texte.
class RecuVente {
  const RecuVente({
    required this.numero,
    required this.boutique,
    required this.articleNom,
    required this.codeArticle,
    required this.categorie,
    required this.plateforme,
    required this.dateVente,
    required this.prix,
    required this.frais,
  });

  final String numero;

  /// Nom de boutique (Mon compte), « Ma boutique » si non défini.
  final String boutique;
  final String articleNom;

  /// Code inventaire SF-0001 de l'article.
  final String codeArticle;
  final String categorie;

  /// Plateforme de la vente, « Non renseignée » si vide.
  final String plateforme;
  final DateTime dateVente;

  /// Prix payé par l'acheteur.
  final double prix;

  /// Frais réels supportés par le vendeur (plateforme, envoi…).
  final double frais;

  /// Ce que le vendeur encaisse net de frais (hors prix d'achat,
  /// qui ne regarde pas l'acheteur).
  double get netVendeur => prix - frais;

  /// Texte du reçu, proprement formaté, prêt à copier/partager.
  String get texte {
    final lignes = <String>[
      'REÇU DE VENTE',
      boutique,
      'N° $numero',
      '',
      'Article : $articleNom ($codeArticle)',
      'Catégorie : $categorie',
      'Plateforme : $plateforme',
      'Date : ${formaterDateRecu(dateVente)}',
      '',
      'Prix de vente : ${formaterEurosRecu(prix)}',
      if (frais > 0) 'Frais : ${formaterEurosRecu(frais)}',
      '',
      mentionRecu,
      'Merci pour votre achat !',
    ];
    return lignes.join('\n');
  }
}

/// Construit le reçu d'une vente jointe à son article.
RecuVente construireRecu(VenteAvecArticle vente, {required String boutique}) {
  final nomBoutique = boutique.trim();
  final plateforme = vente.vente.plateforme.trim();
  return RecuVente(
    numero: numeroRecu(vente.vente.dateVente, vente.vente.id),
    boutique: nomBoutique.isEmpty ? 'Ma boutique' : nomBoutique,
    articleNom: vente.article.nom,
    codeArticle: codeInventaire(vente.article.id),
    categorie: vente.article.categorie,
    plateforme: plateforme.isEmpty ? 'Non renseignée' : plateforme,
    dateVente: vente.vente.dateVente,
    prix: vente.vente.prixReel,
    frais: vente.vente.fraisReels,
  );
}
